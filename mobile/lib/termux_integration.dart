import 'package:android_intent_plus/android_intent.dart';
import 'package:flutter/material.dart';

/// Optional Android bridge to the separately installed Termux application.
/// Only fixed, read-only diagnostic commands are exposed by this UI.
class TermuxIntegrationSection extends StatefulWidget {
  const TermuxIntegrationSection({super.key});

  @override
  State<TermuxIntegrationSection> createState() => _TermuxIntegrationSectionState();
}

class _TermuxIntegrationSectionState extends State<TermuxIntegrationSection> {
  bool busy = false;
  String? status;

  Future<void> _openTermux() async {
    try {
      final intent = AndroidIntent(
        action: 'android.intent.action.MAIN',
        category: 'android.intent.category.LAUNCHER',
        package: 'com.termux',
      );
      final available = await intent.canResolveActivity();
      if (available != true) {
        setState(() => status = 'Termux is not installed. Install it from the official source, then return here.');
        return;
      }
      await intent.launch();
      setState(() => status = 'Termux opened. Complete its first-run setup before using the bridge.');
    } catch (_) {
      setState(() => status = 'Could not open Termux. Check that it is installed and enabled.');
    }
  }

  Future<void> _runSafeCheck() async {
    if (busy) return;
    setState(() { busy = true; status = null; });
    try {
      // The app sends only a fixed, read-only diagnostic script. No user-entered
      // shell text, network scanning, privilege escalation or destructive action.
      final intent = AndroidIntent(
        action: 'com.termux.RUN_COMMAND',
        package: 'com.termux',
        componentName: 'com.termux.app.RunCommandService',
        arguments: <String, dynamic>{
          'com.termux.RUN_COMMAND_PATH': '/data/data/com.termux/files/usr/bin/sh',
          'com.termux.RUN_COMMAND_WORKDIR': '/data/data/com.termux/files/home',
          'com.termux.RUN_COMMAND_BACKGROUND': false,
          'com.termux.RUN_COMMAND_LABEL': 'AI NEXUS safe device check',
          'com.termux.RUN_COMMAND_DESCRIPTION': 'Read-only local account, system and working-directory information.',
        },
        arrayArguments: <String, List<dynamic>>{
          'com.termux.RUN_COMMAND_ARGUMENTS': <String>[
            '-lc',
            'printf "AI NEXUS 10K Termux bridge\\n"; id; uname -a; pwd',
          ],
        },
      );
      await intent.sendService();
      setState(() => status = 'The safe check was sent to Termux. View its terminal session for the output.');
    } catch (_) {
      setState(() => status = 'Termux did not accept the command. Check the setup steps below, then try again.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF38BDF8).withValues(alpha: .3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Row(children: [
          Icon(Icons.terminal, color: Color(0xFF38BDF8), size: 25),
          SizedBox(width: 10),
          Expanded(child: Text('TERMUX INTEGRATION', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: .7))),
        ]),
        const SizedBox(height: 8),
        const Text(
          'Connect AI NEXUS 10K to the separate Termux Android app. Termux is not bundled into this APK and must be installed separately.',
          style: TextStyle(color: Colors.white70, height: 1.45, fontSize: 12),
        ),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          FilledButton.tonalIcon(
            onPressed: busy ? null : _openTermux,
            icon: const Icon(Icons.open_in_new),
            label: const Text('Open Termux'),
          ),
          FilledButton.icon(
            onPressed: busy ? null : _runSafeCheck,
            icon: busy
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.verified_user_outlined),
            label: const Text('Run safe device check'),
          ),
        ]),
        if (status != null) ...[
          const SizedBox(height: 10),
          Text(status!, style: const TextStyle(color: Color(0xFF7DD3FC), fontSize: 12)),
        ],
        const SizedBox(height: 14),
        const Text('One-time setup', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        const Text(
          '1. Install and open Termux from its official source.\n'
          '2. In Termux, edit ~/.termux/termux.properties and set allow-external-apps=true.\n'
          '3. In Android Settings, open AI NEXUS 10K → Permissions → Additional permissions and allow “Run commands in Termux environment”.\n'
          '4. Restart Termux, then return and try the safe device check.',
          style: TextStyle(color: Colors.white60, fontSize: 11, height: 1.55),
        ),
        const SizedBox(height: 8),
        const SelectableText(
          'Official guide: https://github.com/termux/termux-app/wiki/RUN_COMMAND-Intent',
          style: TextStyle(color: Color(0xFF38BDF8), fontSize: 11, height: 1.4),
        ),
        const SizedBox(height: 8),
        const Text(
          'Safety: this bridge currently exposes only a fixed read-only local check. Do not grant RUN_COMMAND permission to apps you do not trust.',
          style: TextStyle(color: Colors.orangeAccent, fontSize: 11, height: 1.4),
        ),
      ]),
    );
  }
}
