import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

/// Connects only to the Termux bridge on this same Android device.
class TerminalBridgePage extends StatefulWidget {
  const TerminalBridgePage({super.key});
  @override
  State<TerminalBridgePage> createState() => _TerminalBridgePageState();
}

class _TerminalBridgePageState extends State<TerminalBridgePage> {
  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'nexus_local_bridge_token';
  static final _baseUri = Uri.parse('http://localhost:8765');
  static const _commands = <({String id, String label, IconData icon})>[
    (id: 'whoami', label: 'Current user', icon: Icons.person_outline),
    (id: 'pwd', label: 'Working directory', icon: Icons.folder_outlined),
    (id: 'id', label: 'User and group IDs', icon: Icons.badge_outlined),
    (id: 'uname', label: 'System information', icon: Icons.phone_android),
    (id: 'disk', label: 'Disk usage', icon: Icons.storage_outlined),
    (id: 'memory', label: 'Memory usage', icon: Icons.memory),
    (id: 'ip', label: 'Network interfaces', icon: Icons.wifi),
    (id: 'routes', label: 'Network routes', icon: Icons.route_outlined),
  ];

  final _tokenController = TextEditingController();
  final _client = http.Client();
  bool _hasSavedToken = false, _connected = false, _busy = false;
  String? _error;
  String _output = 'Connect to your Termux bridge to run a diagnostic.';

  @override
  void initState() { super.initState(); _restoreToken(); }

  Future<void> _restoreToken() async {
    final saved = await _storage.read(key: _tokenKey);
    if (!mounted) return;
    if (saved != null && saved.isNotEmpty) {
      _tokenController.text = saved;
      setState(() => _hasSavedToken = true);
    }
  }

  Future<Map<String, dynamic>> _runRequest(String command, String token) async {
    final response = await _client.post(
      _baseUri.resolve('/run'),
      headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
      body: jsonEncode({'command': command}),
    ).timeout(const Duration(seconds: 12));
    final decoded = jsonDecode(response.body);
    if (decoded is! Map) throw const FormatException('Unexpected local bridge response.');
    if (response.statusCode != 200) {
      throw Exception(decoded['error']?.toString() ?? 'Bridge request failed (HTTP ${response.statusCode}).');
    }
    return Map<String, dynamic>.from(decoded);
  }

  Future<void> _connect() async {
    if (_busy) return;
    final token = _tokenController.text.trim();
    if (token.isEmpty) { setState(() => _error = 'Enter the private token created in Termux.'); return; }
    setState(() { _busy = true; _error = null; _connected = false; });
    try {
      final health = await _client.get(_baseUri.resolve('/health')).timeout(const Duration(seconds: 8));
      if (health.statusCode != 200) throw Exception('Local bridge health check failed.');
      final result = await _runRequest('whoami', token);
      await _storage.write(key: _tokenKey, value: token);
      if (!mounted) return;
      setState(() {
        _hasSavedToken = true;
        _connected = true;
        _output = (result['output'] ?? '').toString();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Could not connect: ${e.toString().replaceFirst('Exception: ', '')}');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _runCommand(String command) async {
    if (_busy || !_connected) return;
    setState(() { _busy = true; _error = null; });
    try {
      final result = await _runRequest(command, _tokenController.text.trim());
      if (!mounted) return;
      setState(() {
        final output = (result['output'] ?? '').toString();
        final error = (result['error'] ?? '').toString();
        _output = output.isEmpty ? error : output;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _forgetToken() async {
    await _storage.delete(key: _tokenKey);
    if (!mounted) return;
    setState(() {
      _tokenController.clear(); _hasSavedToken = false; _connected = false;
      _output = 'Private token cleared from this app.'; _error = null;
    });
  }

  @override
  void dispose() { _tokenController.dispose(); _client.close(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kali / Termux Terminal')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: const Color(0xFF172033),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(Icons.security, color: _connected ? Colors.greenAccent : Colors.orangeAccent),
                  const SizedBox(width: 9),
                  Expanded(child: Text(_connected ? 'LOCAL BRIDGE CONNECTED' : 'LOCAL BRIDGE NOT CONNECTED',
                    style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: .5))),
                ]),
                const SizedBox(height: 8),
                const Text('Connects to Termux on this phone only (localhost:8765). Keep the Termux bridge running.',
                  style: TextStyle(color: Colors.white60, fontSize: 12, height: 1.4)),
                const SizedBox(height: 14),
                TextField(
                  controller: _tokenController, obscureText: true, autocorrect: false, enableSuggestions: false,
                  decoration: InputDecoration(
                    labelText: 'Private Termux bridge token',
                    helperText: _hasSavedToken ? 'Token saved securely on this device.' : 'Paste the token from Termux.',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(tooltip: 'Clear saved token',
                      onPressed: _hasSavedToken && !_busy ? _forgetToken : null,
                      icon: const Icon(Icons.delete_outline)),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(width: double.infinity, child: FilledButton.icon(
                  onPressed: _busy ? null : _connect,
                  icon: _busy
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.link),
                  label: Text(_busy ? 'Connecting...' : 'Save token & connect'),
                )),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(_error!, style: const TextStyle(color: Colors.orangeAccent)),
                ],
              ]),
            ),
          ),
          const SizedBox(height: 12),
          const Text('APPROVED DIAGNOSTICS', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: .8)),
          const SizedBox(height: 4),
          const Text('Read-only commands only. Arbitrary shell commands are disabled.',
            style: TextStyle(color: Colors.white54, fontSize: 12)),
          const SizedBox(height: 8),
          ..._commands.map((command) => Card(
            color: const Color(0xFF111827),
            child: ListTile(
              enabled: _connected && !_busy,
              leading: Icon(command.icon, color: const Color(0xFF38BDF8)),
              title: Text(command.label), trailing: const Icon(Icons.play_arrow),
              onTap: () => _runCommand(command.id),
            ),
          )),
          const SizedBox(height: 12),
          const Text('COMMAND OUTPUT', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: .8)),
          const SizedBox(height: 8),
          Container(
            width: double.infinity, padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFF050914), borderRadius: BorderRadius.circular(12)),
            child: SelectableText(_output,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12, height: 1.45)),
          ),
          const SizedBox(height: 18),
          const Text('This connects to Termux only; Kali NetHunter must be installed separately for Kali tools. The token stays in Android secure storage. Requests stay on this phone, not Railway. Never share the token.',
            style: TextStyle(color: Colors.white54, fontSize: 11, height: 1.4)),
        ],
      ),
    );
  }
}
