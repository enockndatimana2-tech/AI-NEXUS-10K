import 'package:flutter/material.dart';

const Color _securityBlue = Color(0xFF38BDF8);
const Color _securityPanel = Color(0xFF111827);

class SecurityLabPage extends StatelessWidget {
  const SecurityLabPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              colors: [Color(0xFF312E81), Color(0xFF075985), Color(0xFF111827)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.security, color: _securityBlue, size: 34),
              SizedBox(height: 14),
              Text('CYBERSECURITY & KALI LINUX',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text(
                'Learn ethical security testing, Linux fundamentals, network defense and incident response in authorized labs.',
                style: TextStyle(color: Colors.white70, height: 1.45),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _notice(
          Icons.verified_user_outlined,
          'Authorized learning only',
          'Only test devices, accounts, networks and websites that you own or have explicit permission to assess. This learning area does not attack or scan external systems.',
          Colors.greenAccent,
        ),
        const SizedBox(height: 18),
        const Text('LEARNING PATH',
            style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.1)),
        const SizedBox(height: 10),
        const _LessonCard(
          number: '01',
          icon: Icons.terminal,
          title: 'Kali Linux foundations',
          description: 'Understand Kali Linux, its desktop, terminal, package management, users, permissions and filesystem.',
          topics: 'Linux commands • files and folders • permissions • apt packages',
        ),
        const _LessonCard(
          number: '02',
          icon: Icons.lan_outlined,
          title: 'Networking and discovery',
          description: 'Learn IP addresses, DNS, ports, TCP/UDP, routing and how to inventory your own lab network safely.',
          topics: 'TCP/IP • DNS • ports • Wi-Fi security • network inventory',
        ),
        const _LessonCard(
          number: '03',
          icon: Icons.web,
          title: 'Web application security',
          description: 'Study authentication, access control, input validation, HTTPS, secure sessions and common web risks.',
          topics: 'OWASP Top 10 • secure coding • session safety • API security',
        ),
        const _LessonCard(
          number: '04',
          icon: Icons.shield_outlined,
          title: 'Defensive security',
          description: 'Harden devices, update software, configure firewalls, use strong authentication and review security logs.',
          topics: 'Patching • firewalls • MFA • backups • log review',
        ),
        const _LessonCard(
          number: '05',
          icon: Icons.manage_search,
          title: 'Vulnerability assessment',
          description: 'Learn how to scope an assessment, document findings, rate risk and recommend fixes without exploiting real targets.',
          topics: 'Permission and scope • safe scanning • risk ratings • remediation',
        ),
        const _LessonCard(
          number: '06',
          icon: Icons.emergency_outlined,
          title: 'Incident response',
          description: 'Practice identifying suspicious activity, preserving evidence, containing incidents and recovering safely.',
          topics: 'Triage • evidence handling • containment • recovery',
        ),
        const SizedBox(height: 18),
        const Text('KALI LINUX ON ANDROID',
            style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.1)),
        const SizedBox(height: 10),
        _notice(
          Icons.phone_android,
          'Use Kali NetHunter Rootless',
          'On a supported Android device, Kali NetHunter Rootless can provide a Kali environment without rooting. It is a separate installation and is not embedded in AI NEXUS 10K. Check the official installation guide and device requirements first.',
          _securityBlue,
        ),
        const SizedBox(height: 10),
        const SelectableText(
          'Official guide: https://www.kali.org/docs/nethunter/nethunter-rootless/',
          style: TextStyle(color: _securityBlue, height: 1.5),
        ),
        const SizedBox(height: 18),
        const Text('SAFE PRACTICE LABS',
            style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.1)),
        const SizedBox(height: 10),
        const _LessonCard(
          number: 'LAB',
          icon: Icons.home_work_outlined,
          title: 'Build a private practice lab',
          description: 'Use a local virtual machine or intentionally vulnerable training environment isolated from public networks. Keep snapshots and never use real personal data.',
          topics: 'Local-only • isolated network • test accounts • written scope',
        ),
        const SizedBox(height: 12),
        _notice(
          Icons.info_outline,
          'What this feature currently provides',
          'This is a built-in learning guide. It does not install Kali, provide a remote terminal, run penetration-testing commands, or claim to connect security tools. Interactive lab features can be added later with explicit authorization and safe isolation.',
          Colors.orangeAccent,
        ),
      ],
    );
  }
}

Widget _notice(IconData icon, String title, String body, Color accent) {
  return Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: _securityPanel,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: accent.withValues(alpha: .28)),
    ),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: accent, size: 23),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 5),
        Text(body, style: const TextStyle(color: Colors.white70, height: 1.45, fontSize: 12)),
      ])),
    ]),
  );
}

class _LessonCard extends StatelessWidget {
  final String number;
  final IconData icon;
  final String title;
  final String description;
  final String topics;

  const _LessonCard({
    required this.number,
    required this.icon,
    required this.title,
    required this.description,
    required this.topics,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: _securityPanel,
      margin: const EdgeInsets.only(bottom: 9),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CircleAvatar(
            backgroundColor: const Color(0xFF1E3A5F),
            child: Icon(icon, color: _securityBlue),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('$number  $title', style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(description, style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.4)),
            const SizedBox(height: 7),
            Text(topics, style: const TextStyle(color: _securityBlue, fontSize: 11, height: 1.4)),
          ])),
        ]),
      ),
    );
  }
}
