import 'package:flutter/material.dart';
import 'biometric_service.dart';

class BiometricSettingsPage extends StatefulWidget {
  const BiometricSettingsPage({super.key});

  @override
  State<BiometricSettingsPage> createState() => _BiometricSettingsPageState();
}

class _BiometricSettingsPageState extends State<BiometricSettingsPage> {
  final _service = NexusBiometricService();
  bool _loading = true;
  bool _enabled = false;
  bool _supported = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final supported = await _service.isDeviceSupported;
    final enabled = await _service.isEnabled;
    if (!mounted) return;
    setState(() {
      _supported = supported;
      _enabled = enabled;
      _loading = false;
    });
  }

  Future<void> _toggle() async {
    setState(() { _loading = true; _message = null; });
    final passed = _enabled
        ? await _service.disable()
        : await _service.enable();
    if (!mounted) return;
    final enabled = await _service.isEnabled;
    setState(() {
      _enabled = enabled;
      _loading = false;
      _message = passed
          ? (enabled ? 'Biometric unlock enabled.' : 'Biometric unlock disabled.')
          : 'Authentication was cancelled or could not be completed. No setting was changed.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Biometric unlock')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(Icons.fingerprint, size: 76, color: Color(0xFF38BDF8)),
          const SizedBox(height: 18),
          const Text('Protect your AI NEXUS session',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center),
          const SizedBox(height: 12),
          const Text(
            'When enabled, Android asks you to authenticate before an existing signed-in session opens after the app is restarted. Your phone decides whether to use face, fingerprint, PIN or pattern. AI NEXUS never receives your biometric data.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, height: 1.5),
          ),
          const SizedBox(height: 22),
          Card(
            child: ListTile(
              leading: Icon(_supported ? Icons.verified_user : Icons.warning_amber,
                  color: _supported ? Colors.greenAccent : Colors.orangeAccent),
              title: Text(_supported ? 'Device authentication available' : 'Device authentication unavailable'),
              subtitle: Text(_supported
                  ? 'Android reports that a secure device authentication method is supported.'
                  : 'Set up a screen lock and supported biometric method in Android Settings, then try again.'),
            ),
          ),
          const SizedBox(height: 14),
          if (_message != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(_message!, style: const TextStyle(color: Colors.white70)),
            ),
          FilledButton.icon(
            onPressed: _loading || !_supported ? null : _toggle,
            icon: Icon(_enabled ? Icons.lock_open : Icons.fingerprint),
            label: Text(_loading ? 'Please wait…' : _enabled ? 'Turn off biometric unlock' : 'Enable biometric unlock'),
          ),
          const SizedBox(height: 18),
          const Text(
            'You can still sign in with your account password if you turn this feature off. This setting is stored securely on this device and does not change your account password.',
            style: TextStyle(fontSize: 12, color: Colors.white54, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class BiometricLockPage extends StatefulWidget {
  final Future<bool> Function() onUnlock;
  final VoidCallback onSignOut;
  const BiometricLockPage({super.key, required this.onUnlock, required this.onSignOut});

  @override
  State<BiometricLockPage> createState() => _BiometricLockPageState();
}

class _BiometricLockPageState extends State<BiometricLockPage> {
  bool _busy = false;
  String? _error;

  Future<void> _unlock() async {
    if (_busy) return;
    setState(() { _busy = true; _error = null; });
    final ok = await widget.onUnlock();
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (!ok) _error = 'Authentication was not completed. Try again or sign in with your password.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.lock, size: 64, color: Color(0xFF38BDF8)),
                const SizedBox(height: 18),
                const Text('AI NEXUS 10K is locked',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                const Text('Authenticate with your Android device to continue.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70)),
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Text(_error!, textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.orangeAccent)),
                ],
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _busy ? null : _unlock,
                  icon: const Icon(Icons.fingerprint),
                  label: Text(_busy ? 'Checking…' : 'Unlock'),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: _busy ? null : widget.onSignOut,
                  child: const Text('Sign out and use password'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
