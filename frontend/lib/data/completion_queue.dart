import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'api/api_client.dart';
import 'api/api_error.dart';
import 'models/session.dart';

class CompletionQueue {
  CompletionQueue({
    required SharedPreferences prefs,
    required ApiClient api,
    this.retryInterval = const Duration(seconds: 3),
  }) : _prefs = prefs,
       _api = api;

  static const _key = 'qs_pending_completion';

  final SharedPreferences _prefs;
  final ApiClient _api;
  final Duration retryInterval;

  String? _pendingCode;
  CompletionRequest? _pendingReq;
  Completer<CompletionResult>? _completer;
  Timer? _retryTimer;
  bool _inFlight = false;

  CompletionRequest? get pendingRequest => _pendingReq;

  /// Restores any unacknowledged completion saved before a restart.
  void restore() {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return;
    try {
      final map = (jsonDecode(raw) as Map).cast<String, dynamic>();
      _pendingCode = map['code'] as String?;
      _pendingReq = CompletionRequest.fromJson((map['request'] as Map).cast<String, dynamic>());
    } catch (_) {
      unawaited(_prefs.remove(_key));
    }
  }

  Future<CompletionResult> enqueue(String code, CompletionRequest req) async {
    _cancelPending(const ApiException(ApiErrorCode.missionMismatch));
    _pendingCode = code;
    _pendingReq = req;
    final completer = Completer<CompletionResult>();
    _completer = completer;
    await _prefs.setString(_key, jsonEncode({'code': code, 'request': req.toJson()}));
    unawaited(_attempt());
    return completer.future;
  }

  void flush() {
    if (_pendingCode != null && _pendingReq != null && !_inFlight) {
      _retryTimer?.cancel();
      unawaited(_attempt());
    }
  }

  void pruneForMission(String? activeMissionId) {
    final req = _pendingReq;
    if (req == null) return;
    if (activeMissionId == null || req.missionId != activeMissionId) {
      _cancelPending(const ApiException(ApiErrorCode.missionMismatch));
      unawaited(_prefs.remove(_key));
    }
  }

  Future<void> clear() async {
    _cancelPending(null);
    await _prefs.remove(_key);
  }

  Future<void> _attempt() async {
    final code = _pendingCode;
    final req = _pendingReq;
    if (code == null || req == null || _inFlight) return;
    _inFlight = true;
    try {
      final result = await _api.complete(code, req);
      if (_pendingReq?.clientRequestId == req.clientRequestId) {
        final c = _completer;
        _resetState();
        await _prefs.remove(_key);
        if (c != null && !c.isCompleted) c.complete(result);
      }
    } on ApiException catch (e) {
      if (_pendingReq?.clientRequestId != req.clientRequestId) return;
      if (e.code == ApiErrorCode.tooFast) {
        _scheduleRetry(const Duration(seconds: 1));
      } else if (e.code == ApiErrorCode.rateLimited) {
        _scheduleRetry(e.retryAfter ?? retryInterval);
      } else if (e.isTransient) {
        _scheduleRetry(retryInterval);
      } else {
        final c = _completer;
        _resetState();
        await _prefs.remove(_key);
        if (c != null && !c.isCompleted) c.completeError(e);
      }
    } catch (_) {
      if (_pendingReq?.clientRequestId == req.clientRequestId) {
        _scheduleRetry(retryInterval);
      }
    } finally {
      _inFlight = false;
    }
  }

  void _scheduleRetry(Duration delay) {
    _retryTimer?.cancel();
    _retryTimer = Timer(delay, () => unawaited(_attempt()));
  }

  void _cancelPending(Object? error) {
    final c = _completer;
    _resetState();
    if (c != null && !c.isCompleted && error != null) {
      c.completeError(error);
    }
  }

  void _resetState() {
    _retryTimer?.cancel();
    _retryTimer = null;
    _pendingCode = null;
    _pendingReq = null;
    _completer = null;
  }
}
