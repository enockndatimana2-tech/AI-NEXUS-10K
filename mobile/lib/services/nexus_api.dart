import 'dart:convert';

import 'package:http/http.dart' as http;

/// Configure with --dart-define=NEXUS_API_BASE_URL=https://your-api.example.com
class NexusApi {
  NexusApi({http.Client? client}) : _client = client ?? http.Client();

  static const String _configuredBaseUrl = String.fromEnvironment(
    'NEXUS_API_BASE_URL',
    defaultValue: '',
  );
  final http.Client _client;
  String get _baseUrl => _configuredBaseUrl.replaceFirst(RegExp(r'/+$'), '');
  bool get isConfigured => _baseUrl.isNotEmpty;

  Future<bool> checkHealth() async {
    if (!isConfigured) return false;
    final response = await _client.get(Uri.parse('$_baseUrl/health')).timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) return false;
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return body['status'] == 'ok';
  }

  Future<List<DiscoveryCandidate>> getDiscoveryCandidates({String? query, String? category}) async {
    if (!isConfigured) {
      throw const NexusApiException('API address is not configured. Rebuild with NEXUS_API_BASE_URL.');
    }
    final uri = Uri.parse('$_baseUrl/api/v1/discovery/candidates').replace(queryParameters: {
      if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
      if (category != null && category.trim().isNotEmpty) 'category': category.trim(),
    });
    final response = await _client.get(uri, headers: const {'Accept': 'application/json'}).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw NexusApiException('Discovery request failed (${response.statusCode}).');
    }
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final items = decoded['items'] as List<dynamic>? ?? const [];
    return items.map((item) => DiscoveryCandidate.fromJson(item as Map<String, dynamic>)).toList();
  }

  void close() => _client.close();
}

class DiscoveryCandidate {
  const DiscoveryCandidate({required this.id, required this.name, required this.description, required this.category, required this.provider, required this.docsUrl, required this.capabilities, required this.status});
  final String id, name, description, category, provider, docsUrl, status;
  final List<String> capabilities;
  factory DiscoveryCandidate.fromJson(Map<String, dynamic> json) => DiscoveryCandidate(
    id: json['id']?.toString() ?? '',
    name: json['name']?.toString() ?? 'Unnamed tool',
    description: json['description']?.toString() ?? '',
    category: json['category']?.toString() ?? 'Other',
    provider: json['provider']?.toString() ?? 'Unknown',
    docsUrl: json['docs_url']?.toString() ?? '',
    capabilities: (json['capabilities'] as List<dynamic>? ?? const []).map((value) => value.toString()).toList(),
    status: json['status']?.toString() ?? 'unverified',
  );
}

class NexusApiException implements Exception {
  const NexusApiException(this.message);
  final String message;
  @override
  String toString() => message;
}