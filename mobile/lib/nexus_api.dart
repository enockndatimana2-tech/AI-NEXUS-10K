import 'dart:convert';
import 'package:http/http.dart' as http;
class NexusApi {
  static const baseUrl = 'https://ai-nexus-10k-production.up.railway.app';
  final http.Client _client;
  NexusApi({http.Client? client}) : _client = client ?? http.Client();
  Future<List<Map<String, dynamic>>> integrations({String query = ''}) async {
    final uri = Uri.parse('$baseUrl/api/v1/integrations').replace(queryParameters: {'limit': '100', if (query.trim().isNotEmpty) 'q': query.trim()});
    final response = await _client.get(uri).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) throw Exception('Registry request failed.');
    final data = jsonDecode(response.body);
    if (data is! List) throw const FormatException('Unexpected registry response.');
    return data.cast<Map<String, dynamic>>();
  }
  Future<List<Map<String, dynamic>>> candidates({String query = ''}) async {
    final uri = Uri.parse('$baseUrl/api/v1/discovery/candidates').replace(queryParameters: {if (query.trim().isNotEmpty) 'q': query.trim()});
    final response = await _client.get(uri).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) throw Exception('Discovery request failed.');
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (data['items'] as List).cast<Map<String, dynamic>>();
  }
  Future<String> chat(List<Map<String, String>> messages) async {
    final response = await _client.post(
      Uri.parse('$baseUrl/api/v1/chat'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'messages': messages}),
    ).timeout(const Duration(seconds: 70));
    final data = jsonDecode(response.body);
    if (response.statusCode != 200) {
      final detail = data is Map ? data['detail'] : null;
      throw Exception(detail?.toString() ?? 'AI request failed.');
    }
    if (data is! Map || data['reply'] is! String) {
      throw const FormatException('Unexpected AI response.');
    }
    return data['reply'] as String;
  }
  void close() => _client.close();
}
