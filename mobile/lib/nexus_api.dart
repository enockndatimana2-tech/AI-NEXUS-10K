import 'dart:convert';
import 'package:http/http.dart' as http;

class NexusApi {
  // Set with: flutter build apk --dart-define=API_BASE_URL=https://your-railway-domain.up.railway.app
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://ai-nexus-10k-production.up.railway.app',
  );
  static String? authToken;

  Map<String, String> get _authHeaders => {
    if (authToken != null) 'Authorization': 'Bearer $authToken',
  };
  final http.Client _client;

  NexusApi({http.Client? client}) : _client = client ?? http.Client();

  Uri _uri(String path, [Map<String, String>? query]) {
    final configured = baseUrl.trim();
    if (configured.isEmpty) {
      throw StateError(
        'Backend URL is not configured. Build the app with '
        '--dart-define=API_BASE_URL=https://YOUR-RAILWAY-DOMAIN.up.railway.app',
      );
    }
    final parsed = Uri.tryParse(configured);
    if (parsed == null || !parsed.hasAuthority ||
        (parsed.scheme != 'https' && parsed.scheme != 'http')) {
      throw StateError('API_BASE_URL must be a valid http:// or https:// URL.');
    }
    return parsed.resolve(path).replace(queryParameters: query);
  }

  Future<Map<String, dynamic>> register(String email, String password) async {
    return _authRequest('/api/v1/auth/register', email, password);
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    return _authRequest('/api/v1/auth/login', email, password);
  }

  Future<Map<String, dynamic>> _authRequest(String path, String email, String password) async {
    final uri = _uri(path);
    final headers = {'Content-Type': 'application/json'};
    final body = jsonEncode({'email': email.trim(), 'password': password});
    late http.Response response;

    // Mobile DNS lookups can fail briefly while the network switches between
    // cellular/Wi-Fi. Retry a host-lookup failure once before showing an error.
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        response = await _client.post(uri, headers: headers, body: body)
            .timeout(const Duration(seconds: 25));
        break;
      } catch (e) {
        final message = e.toString().toLowerCase();
        final dnsFailure = message.contains('failed host lookup') ||
            message.contains('no address associated with hostname') ||
            message.contains('socketexception');
        if (!dnsFailure || attempt == 1) {
          if (dnsFailure) {
            throw Exception(
              'Cannot find the AI NEXUS server. Check your internet connection '
              'and try again.',
            );
          }
          rethrow;
        }
        await Future.delayed(const Duration(milliseconds: 800));
      }
    }
    final data = jsonDecode(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300 || data is! Map) {
      final detail = data is Map ? data['detail'] : null;
      throw Exception(detail?.toString() ?? 'Account request failed (HTTP ${response.statusCode}).');
    }
    return Map<String, dynamic>.from(data);
  }

  Future<Map<String, dynamic>> currentUser() async {
    final response = await _client.get(_uri('/api/v1/auth/me'), headers: _authHeaders)
        .timeout(const Duration(seconds: 20));
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw Exception('Session expired. Please sign in again.');
    }
    if (response.statusCode != 200) {
      throw Exception('Unable to verify your session right now (HTTP ${response.statusCode}). Please retry.');
    }
    return Map<String, dynamic>.from(jsonDecode(response.body) as Map);
  }

  Future<Map<String, dynamic>> myUsage() async {
    final response = await _client.get(_uri('/api/v1/auth/usage'), headers: _authHeaders)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) throw Exception('Could not load account analytics.');
    return Map<String, dynamic>.from(jsonDecode(response.body) as Map);
  }

  Future<void> recordEvent(String eventType) async {
    if (authToken == null) return;
    // Analytics must never block a screen or create an unhandled async error.
    // A failed event write is non-critical; core app requests continue normally.
    try {
      await _client.post(_uri('/api/v1/events', {'event_type': eventType}),
        headers: _authHeaders).timeout(const Duration(seconds: 8));
    } catch (_) {
      // Best-effort telemetry only.
    }
  }

  Future<bool> health() async {
    final response = await _client.get(_uri('/health'))
        .timeout(const Duration(seconds: 15));
    return response.statusCode == 200;
  }

  Future<List<Map<String, dynamic>>> integrations({String query = ''}) async {
    final uri = _uri('/api/v1/integrations', {
      'limit': '100',
      if (query.trim().isNotEmpty) 'q': query.trim(),
    });
    final response = await _client.get(uri, headers: _authHeaders).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw Exception('Registry request failed (HTTP ${response.statusCode}).');
    }
    final data = jsonDecode(response.body);
    if (data is! List) throw const FormatException('Unexpected registry response.');
    return data.cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> candidates({String query = ''}) async {
    final uri = _uri('/api/v1/discovery/candidates', {
      if (query.trim().isNotEmpty) 'q': query.trim(),
    });
    final response = await _client.get(uri).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw Exception('Discovery request failed (HTTP ${response.statusCode}).');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (data['items'] as List).cast<Map<String, dynamic>>();
  }

  Future<String> chat(List<Map<String, String>> messages) async {
    final response = await _client.post(
      _uri('/api/v1/chat'),
      headers: {'Content-Type': 'application/json', ..._authHeaders},
      body: jsonEncode({'messages': messages}),
    ).timeout(const Duration(seconds: 70));

    dynamic data;
    try {
      data = jsonDecode(response.body);
    } on FormatException {
      throw Exception('The backend returned an invalid response (HTTP ${response.statusCode}).');
    }
    if (response.statusCode != 200) {
      final detail = data is Map ? data['detail'] : null;
      throw Exception(detail?.toString() ?? 'AI request failed (HTTP ${response.statusCode}).');
    }
    if (data is! Map || data['reply'] is! String) {
      throw const FormatException('Unexpected AI response.');
    }
    return data['reply'] as String;
  }

  Future<Map<String, dynamic>> plugins({String query = '', bool installedOnly = false}) async {
    final response = await _client.get(
      _uri('/api/v1/plugins', {
        if (query.trim().isNotEmpty) 'q': query.trim(),
        if (installedOnly) 'installed_only': 'true',
      }),
      headers: _authHeaders,
    ).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw Exception('Plugin catalog request failed (HTTP ${response.statusCode}).');
    }
    return Map<String, dynamic>.from(jsonDecode(response.body) as Map);
  }

  Future<void> installPlugin(String pluginId) async {
    final response = await _client.post(
      _uri('/api/v1/plugins/$pluginId/install'),
      headers: _authHeaders,
    ).timeout(const Duration(seconds: 20));
    if (response.statusCode != 201) {
      final data = jsonDecode(response.body);
      throw Exception(data is Map ? data['detail']?.toString() ?? 'Could not install plugin.' : 'Could not install plugin.');
    }
  }

  Future<void> uninstallPlugin(String pluginId) async {
    final response = await _client.delete(
      _uri('/api/v1/plugins/$pluginId/install'),
      headers: _authHeaders,
    ).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) throw Exception('Could not uninstall plugin (HTTP ${response.statusCode}).');
  }

  Future<void> updatePluginSettings(String pluginId, {bool? enabled, Map<String, dynamic> settings = const {}}) async {
    final response = await _client.patch(
      _uri('/api/v1/plugins/$pluginId/settings'),
      headers: {'Content-Type': 'application/json', ..._authHeaders},
      body: jsonEncode({
        if (enabled != null) 'enabled': enabled,
        'settings': settings,
      }),
    ).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      final data = jsonDecode(response.body);
      throw Exception(data is Map ? data['detail']?.toString() ?? 'Could not update plugin settings.' : 'Could not update plugin settings.');
    }
  }

  void close() => _client.close();
}
