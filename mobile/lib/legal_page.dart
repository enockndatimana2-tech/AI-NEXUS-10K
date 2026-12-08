import 'package:flutter/material.dart';

class LegalHubPage extends StatelessWidget {
  const LegalHubPage({super.key});

  static const Color accent = Color(0xFF38BDF8);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080D19),
      appBar: AppBar(
        title: const Text('Legal & Privacy'),
        backgroundColor: const Color(0xFF080D19),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'AI NEXUS 10K · IMPORTANT INFORMATION',
            style: TextStyle(color: Colors.white54, fontSize: 11, letterSpacing: 1.1, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _LegalTile(
            icon: Icons.copyright,
            title: 'Copyright',
            subtitle: 'Ownership, third-party licenses and permitted use',
            onTap: () => _open(context, 'Copyright', _copyright),
          ),
          _LegalTile(
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy Policy',
            subtitle: 'What information the app processes and why',
            onTap: () => _open(context, 'Privacy Policy', _privacy),
          ),
          _LegalTile(
            icon: Icons.gavel_outlined,
            title: 'Disclaimer',
            subtitle: 'AI limitations, cybersecurity use and responsibilities',
            onTap: () => _open(context, 'Disclaimer', _disclaimer),
          ),
          const SizedBox(height: 16),
          const Text(
            'These notices describe the current app implementation. They may be updated as features and service providers change.',
            style: TextStyle(color: Colors.white54, fontSize: 12, height: 1.5),
          ),
        ],
      ),
    );
  }

  void _open(BuildContext context, String title, List<_Section> sections) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => _LegalDocumentPage(title: title, sections: sections),
    ));
  }
}

class _LegalTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _LegalTile({required this.icon, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF111827),
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: LegalHubPage.accent),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle, style: const TextStyle(color: Colors.white60, fontSize: 12)),
        trailing: const Icon(Icons.chevron_right, color: Colors.white54),
      ),
    );
  }
}

class _Section {
  final String heading;
  final String body;
  const _Section(this.heading, this.body);
}

class _LegalDocumentPage extends StatelessWidget {
  final String title;
  final List<_Section> sections;
  const _LegalDocumentPage({required this.title, required this.sections});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080D19),
      appBar: AppBar(title: Text(title), backgroundColor: const Color(0xFF080D19)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
        children: [
          Text('AI NEXUS 10K', style: TextStyle(color: LegalHubPage.accent, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
          const SizedBox(height: 16),
          ...sections.map((section) => Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(section.heading, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 7),
                Text(section.body, style: const TextStyle(color: Colors.white70, height: 1.55, fontSize: 13)),
              ],
            ),
          )),
        ],
      ),
    );
  }
}

const List<_Section> _copyright = [
  _Section('Copyright notice', 'Copyright © 2026 AI NEXUS 10K project. All rights reserved, except where a component or dependency is distributed under its own license.'),
  _Section('Project materials', 'Original AI NEXUS 10K branding, interface artwork and project materials are protected to the extent permitted by applicable law. Copying, republishing, modifying, distributing or commercially exploiting those materials requires permission unless applicable law or a separate written license permits it.'),
  _Section('Third-party materials', 'Open-source packages, frameworks, APIs, models, provider names, trademarks and third-party content remain the property of their respective owners and are governed by their own licenses and terms. This notice does not claim ownership of them.'),
  _Section('AI-generated output', 'AI-generated responses may be subject to the connected provider’s terms and applicable law. Check accuracy, rights and permissions before publishing or using generated material.'),
  _Section('Permissions', 'For copyright questions or permission requests, contact the AI NEXUS 10K project publisher through the contact details published with the official app distribution. This notice is informational and is not legal advice.'),
];

const List<_Section> _privacy = [
  _Section('Effective date · 8 December 2026', 'This notice describes the current AI NEXUS 10K implementation and should be updated when data practices, providers or features change.'),
  _Section('Information processed', 'Account information includes your email address, account ID, creation time, and a salted PBKDF2-HMAC-SHA256 password hash. The backend does not store your original password in the users table. Basic usage events include registration, login, dashboard opens, chat sends, integration searches and discovery views. These events are associated with your account; the event records do not contain chat message text.'),
  _Section('AI chat', 'When you send a message, the app sends the conversation messages needed for that request to the AI provider configured by the service operator. The current chat route does not write message text to the app’s account database. The provider processes the request under its own terms and privacy practices. Do not send confidential or sensitive information.'),
  _Section('Termux bridge', 'If you enable the local Termux bridge, the app sends the selected allowlisted diagnostic command and authentication token to the bridge on the same Android device through localhost. The bridge returns command output to the app and is intended to listen only on 127.0.0.1, not the public internet.'),
  _Section('Voice features', 'If you choose speech input, the app requests microphone access and uses Android speech-recognition services. Spoken replies use the device text-to-speech service. Processing may depend on the device and speech service you select.'),
  _Section('How information is used and shared', 'Information is used to authenticate accounts, provide chat, show account activity, operate the integration catalogue, and troubleshoot reliability and security. Account and usage data are processed by the backend host and its configured database/storage provider. Chat content is sent to the configured AI provider. Android speech services may process voice input according to their own terms. The current implementation does not sell personal information as a feature and does not intentionally disclose account details to advertisers.'),
  _Section('Security and retention', 'Passwords are stored as salted hashes. Signed bearer sessions expire after seven days. The mobile app uses secure device storage for session and local bridge credentials where supported. No connected service is guaranteed to be completely secure. Account and usage records remain in the backend database until deleted by the operator or removed under an applicable retention process. Provider-side chat retention is governed by the provider’s policies and settings.'),
  _Section('Your choices and requests', 'You may choose not to use voice features or the local bridge, revoke microphone permission in Android settings, and sign out. The current app does not yet provide self-service account deletion or data export. For access, correction or deletion requests, contact the publisher using the contact details on the official app distribution page; verification may be required.'),
  _Section('Children and changes', 'The service is not designed to knowingly collect personal information from children where parental consent is required. This policy may change as the app develops. The publisher should publish a monitored privacy contact and obtain jurisdiction-specific legal review before public release.'),
  _Section('Contact', 'For privacy questions or requests, contact the AI NEXUS 10K project publisher through the contact details published with the official app distribution. This policy describes the current implementation and is not legal advice.'),
];

const List<_Section> _disclaimer = [
  _Section('AI-generated information', 'AI responses can be inaccurate, incomplete, outdated, misleading or unsuitable. Verify important information with reliable sources and qualified professionals. Do not rely on AI output alone for medical, legal, financial, safety, employment or other high-impact decisions.'),
  _Section('No professional relationship', 'The app does not provide medical, legal, financial or other regulated professional services. Using it does not create a professional-client relationship.'),
  _Section('Cybersecurity and Kali / Termux', 'Cybersecurity features are for education, defensive security and systems you own or are explicitly authorized to assess. You are responsible for obtaining permission before scanning, testing or changing a system. Unauthorized access, disruption, data collection or unlawful activity is prohibited.'),
  _Section('Technical limitations', 'The cybersecurity chat mode provides guidance; it does not mean Kali Linux or NetHunter is installed. The Termux bridge exposes only the diagnostic commands configured in the app and bridge. It is not a general-purpose remote shell. Do not expose unrestricted command execution or make the bridge publicly accessible.'),
  _Section('Third-party services', 'AI models, speech services, hosting and third-party integrations may be operated by independent providers. Their availability, outputs, security, terms and privacy practices are outside the app’s direct control. A catalogue entry does not necessarily mean a provider account is connected, tested, endorsed or available.'),
  _Section('Availability and responsibility', 'The app may change, be interrupted or become unavailable. To the extent permitted by applicable law, it is provided “as is” and “as available”, without guarantees that it will be uninterrupted, error-free, secure or suitable for a particular purpose. You are responsible for how you use the app, checking generated information, protecting your account and device, and complying with applicable laws and third-party terms. Nothing here excludes rights that cannot legally be excluded.'),
  _Section('Legal notice', 'This disclaimer is a general notice, not legal advice. The publisher should obtain legal review before public distribution.'),
];
