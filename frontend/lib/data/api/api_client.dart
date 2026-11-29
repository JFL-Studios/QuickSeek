import 'package:dio/dio.dart';

import '../../core/config.dart';
import '../models/mission.dart';
import '../models/session.dart';
import '../models/settings.dart';
import 'api_error.dart';

class ApiClient {
  ApiClient({
    required AppConfig config,
    required String? Function() tokenProvider,
    Dio? dio,
  }) : _dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: config.apiUrl,
               connectTimeout: config.connectTimeout,
               receiveTimeout: config.receiveTimeout,
               contentType: Headers.jsonContentType,
               responseType: ResponseType.json,
             ),
           ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final explicit = options.extra['token'] as String?;
          final needsAuth = options.extra['auth'] == true;
          final token = explicit ?? (needsAuth ? tokenProvider() : null);
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  final Dio _dio;

  Future<SettingsSchema> settingsSchema() => _get('/v1/settings/schema', SettingsSchema.fromJson);

  Future<List<Mission>> catalog() async {
    final data = await _request<Map<String, dynamic>>('GET', '/v1/missions/catalog');
    return [
      for (final raw in (data['missions'] as List? ?? const []))
        Mission.fromJson((raw as Map).cast<String, dynamic>()),
    ];
  }

  Future<JoinResult> createSession(
    String nickname, {
    String preset = 'classic',
    Map<String, dynamic>? settings,
  }) async {
    final body = <String, dynamic>{
      'nickname': nickname,
      'preset': preset,
      if (settings != null && settings.isNotEmpty) 'settings': settings,
    };
    final data = await _request<Map<String, dynamic>>('POST', '/v1/sessions', data: body);
    return JoinResult.fromJson(data);
  }

  Future<SessionPreview> preview(String code) =>
      _get('/v1/sessions/$code/preview', SessionPreview.fromJson);

  Future<JoinResult> join(String code, String nickname) async {
    final data = await _request<Map<String, dynamic>>(
      'POST',
      '/v1/sessions/$code/players',
      data: {'nickname': nickname},
    );
    return JoinResult.fromJson(data);
  }

  Future<SessionSnapshot> getSession(String code, {String? token}) async {
    final data = await _request<Map<String, dynamic>>(
      'GET',
      '/v1/sessions/$code',
      auth: true,
      token: token,
    );
    return SessionSnapshot.fromJson((data['session'] as Map).cast<String, dynamic>());
  }

  Future<void> leave(String code, {String? token}) async {
    await _request<void>('DELETE', '/v1/sessions/$code/players/me', auth: true, token: token);
  }

  Future<void> kick(String code, String playerId) async {
    await _request<void>('DELETE', '/v1/sessions/$code/players/$playerId', auth: true);
  }

  Future<Settings> updateSettings(String code, Map<String, dynamic> patch) async {
    final data = await _request<Map<String, dynamic>>(
      'PATCH',
      '/v1/sessions/$code/settings',
      data: patch,
      auth: true,
    );
    return Settings.fromJson((data['settings'] as Map).cast<String, dynamic>());
  }

  Future<SessionSnapshot> start(String code) async {
    final data = await _request<Map<String, dynamic>>('POST', '/v1/sessions/$code/start', auth: true);
    return SessionSnapshot.fromJson((data['session'] as Map).cast<String, dynamic>());
  }

  Future<void> skip(String code) async {
    await _request<void>('POST', '/v1/sessions/$code/skip', auth: true);
  }

  Future<void> end(String code) async {
    await _request<void>('POST', '/v1/sessions/$code/end', auth: true);
  }

  Future<void> restart(String code) async {
    await _request<void>('POST', '/v1/sessions/$code/restart', auth: true);
  }

  Future<CompletionResult> complete(String code, CompletionRequest req) async {
    final data = await _request<Map<String, dynamic>>(
      'POST',
      '/v1/sessions/$code/completions',
      data: req.toJson(),
      auth: true,
    );
    return CompletionResult.fromJson(data);
  }

  Future<List<ScoreEntry>> scoreboard(String code) async {
    final data = await _request<Map<String, dynamic>>(
      'GET',
      '/v1/sessions/$code/scoreboard',
      auth: true,
    );
    return [
      for (final raw in (data['scoreboard'] as List? ?? const []))
        ScoreEntry.fromJson((raw as Map).cast<String, dynamic>()),
    ];
  }

  Future<T> _get<T>(String path, T Function(Map<String, dynamic>) decode) async {
    final data = await _request<Map<String, dynamic>>('GET', path);
    return decode(data);
  }

  Future<T> _request<T>(
    String method,
    String path, {
    Object? data,
    bool auth = false,
    String? token,
  }) async {
    final canRetry = method == 'GET';
    var attempt = 0;
    while (true) {
      attempt++;
      try {
        final resp = await _dio.request<dynamic>(
          path,
          data: data,
          options: Options(
            method: method,
            extra: {'auth': auth, 'token': ?token},
          ),
        );
        if (T == dynamic || resp.data == null) return null as T;
        if (resp.data is Map) {
          return (resp.data as Map).cast<String, dynamic>() as T;
        }
        return resp.data as T;
      } on DioException catch (e) {
        final mapped = mapDioError(e);
        if (canRetry && attempt == 1 && mapped.isTransient) {
          await Future<void>.delayed(const Duration(milliseconds: 350));
          continue;
        }
        throw mapped;
      }
    }
  }
}

ApiException mapDioError(DioException e) {
  final resp = e.response;
  if (resp == null) {
    final isTimeout =
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout;
    return ApiException(isTimeout ? ApiErrorCode.timeout : ApiErrorCode.network);
  }

  final retryRaw = resp.headers.value('retry-after');
  final retrySecs = retryRaw == null ? null : int.tryParse(retryRaw.trim());
  final retryAfter = retrySecs != null && retrySecs > 0 ? Duration(seconds: retrySecs) : null;

  final body = resp.data;
  if (body is Map && body['error'] is Map) {
    final err = (body['error'] as Map).cast<String, dynamic>();
    return ApiException(
      ApiErrorCode.fromWire(err['code'] as String?),
      message: err['message'] as String? ?? '',
      field: err['field'] as String?,
      requestId: err['requestId'] as String? ?? resp.headers.value('x-request-id'),
      statusCode: resp.statusCode,
      retryAfter: retryAfter,
    );
  }

  final fallback = switch (resp.statusCode) {
    401 => ApiErrorCode.unauthorized,
    403 => ApiErrorCode.notHost,
    404 => ApiErrorCode.sessionNotFound,
    429 => ApiErrorCode.rateLimited,
    503 => ApiErrorCode.serverFull,
    final s? when s >= 500 => ApiErrorCode.internal,
    _ => ApiErrorCode.unknown,
  };
  return ApiException(
    fallback,
    requestId: resp.headers.value('x-request-id'),
    statusCode: resp.statusCode,
    retryAfter: retryAfter,
  );
}
