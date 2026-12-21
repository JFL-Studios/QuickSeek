/// Build-time configuration (`--dart-define=API_URL=...`).
class AppConfig {
  const AppConfig({
    this.apiUrl = const String.fromEnvironment(
      'API_URL',
      defaultValue: 'https://quickseek.fly.dev',
    ),
    this.connectTimeout = const Duration(seconds: 5),
    this.receiveTimeout = const Duration(seconds: 8),
  });

  final String apiUrl;
  final Duration connectTimeout;
  final Duration receiveTimeout;

  /// WebSocket URL derived from [apiUrl] (http→ws, https→wss).
  /// Preferred over the server's `wsUrl`, whose host is PUBLIC_BASE_URL and is
  /// therefore wrong when talking to a local backend.
  Uri wsUri(String code) {
    final base = Uri.parse(apiUrl);
    return base.replace(
      scheme: base.scheme == 'https' ? 'wss' : 'ws',
      path: '/v1/sessions/$code/ws',
    );
  }
}
