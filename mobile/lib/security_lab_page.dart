import 'package:flutter/material.dart';
import 'termux_integration.dart';

const Color _blue = Color(0xFF38BDF8);
const Color _panel = Color(0xFF111827);

class SecurityLabPage extends StatefulWidget {
  const SecurityLabPage({super.key});
  @override
  State<SecurityLabPage> createState() => _SecurityLabPageState();
}

class _SecurityLabPageState extends State<SecurityLabPage> {
  final Set<int> completed = {};
  int questionIndex = 0;
  int score = 0;
  bool answered = false;

  static const questions = [
    ['What must happen before a security test?', 'Get written permission and define scope', 'Run every scanner', 'Try default passwords', '0', 'Authorization and scope come first.'],
    ['Which command prints the current directory?', 'pwd', 'whoami', 'clear', '0', 'pwd prints the working directory path.'],
    ['What does MFA add?', 'A second verification factor', 'A public password list', 'Faster internet', '0', 'MFA requires another proof of identity.'],
    ['What should you do with suspicious logs?', 'Preserve evidence and investigate', 'Delete them', 'Post them publicly', '0', 'Preserve logs and document the timeline.'],
  ];

  static const labs = [
    ['Linux orientation', 'Use a local Kali or Linux terminal to identify your account, folder and files.', 'Open your local terminal.\nRun: whoami\nRun: pwd\nRun: ls -la\nExplain what each command displays.', 'These commands display local account and directory information.'],
    ['Network basics', 'Understand your own device network configuration.', 'Open network settings on your own device.\nFind its local IP and default gateway.\nIdentify its DNS resolver.\nExplain private versus public IP addresses.', 'Do not scan or probe networks you do not own or administer.'],
    ['Account hardening', 'Improve the security of a test account you control.', 'Use a unique long password.\nEnable MFA.\nReview active sessions.\nStore recovery codes securely.', 'Never share passwords, recovery codes or authentication tokens.'],
    ['Web security review', 'Review a local demo app or an app you have written permission to assess.', 'Write down the authorized scope.\nCheck HTTPS.\nReview sign-in and password reset.\nCheck user-to-user data access controls.\nDocument fixes.', 'Use test accounts and synthetic data. Never test public targets without permission.'],
    ['Incident response tabletop', 'Practice responding to a suspected compromised account.', 'Record what happened and when.\nPreserve logs and evidence.\nContain the account using approved steps.\nRotate credentials and revoke sessions.\nDocument recovery.', 'Do not delete evidence or access another person’s account.'],
  ];

  void answer(int index) {
    if (answered) return;
    setState(() {
      answered = true;
      if (index == int.parse(questions[questionIndex][4])) score++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final q = questions[questionIndex];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              colors: [Color(0xFF312E81), Color(0xFF075985), Color(0xFF111827)],
              begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.security, color: _blue, size: 34),
            SizedBox(height: 14),
            Text('CYBERSECURITY ACADEMY', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('Learn Kali Linux, ethical security testing, secure systems and incident response through guided lessons and practice.',
              style: TextStyle(color: Colors.white70, height: 1.45)),
          ]),
        ),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: _metric('LABS COMPLETED', completed.length.toString() + '/' + labs.length.toString(), Icons.task_alt)),
          const SizedBox(width: 10),
          Expanded(child: _metric('QUIZ SCORE', score.toString() + '/' + questions.length.toString(), Icons.quiz_outlined)),
        ]),
        const SizedBox(height: 16),
        _notice(Icons.verified_user_outlined, 'Authorized learning only',
          'Only assess devices, accounts, networks and websites you own or have explicit permission to test. These labs do not attack or scan external systems.', Colors.greenAccent),
        const SizedBox(height: 20),
        const _Heading('KALI LINUX LEARNING PATH'),
        const _Lesson(Icons.terminal, '01 · Kali Linux foundations', 'Terminal, filesystem, users, permissions and package management.',
          'Kali is a Debian-based Linux distribution for security work. Learn shell basics, paths, users and groups, and keep packages updated.',
          'whoami\npwd\nls -la\ncat /etc/os-release\napt list --upgradable'),
        const _Lesson(Icons.lan_outlined, '02 · Networking fundamentals', 'IP addressing, DNS, ports, TCP/UDP and routing.',
          'Learn how devices receive addresses, how DNS resolves names, why services listen on ports, and how routers move traffic. Inspect your own device first.',
          'ip addr\nip route\ngetent hosts example.com'),
        const _Lesson(Icons.language, '03 · Web and API security', 'Authentication, access control, HTTPS, input validation and OWASP risks.',
          'Study secure sessions, authorization checks, safe input handling, password storage, rate limiting and safe error handling. Use local training apps.',
          'Review HTTPS and certificate status in your browser.\nUse synthetic test accounts only.'),
        const _Lesson(Icons.shield_outlined, '04 · Defensive security', 'Patching, firewalls, MFA, backups and log review.',
          'Apply updates, remove unused services, enable MFA, use least privilege, test backups and monitor security events.',
          'Check updates in operating system settings.\nReview sign-in history and active sessions.'),
        const _Lesson(Icons.manage_search, '05 · Vulnerability management', 'Asset inventory, risk prioritization and remediation.',
          'Create an asset list, confirm authorization, review software versions and vendor advisories, rate findings, fix them and verify remediation.',
          'Asset → Evidence → Risk → Fix → Retest'),
        const _Lesson(Icons.emergency_outlined, '06 · Digital forensics and incident response', 'Triage, evidence preservation, containment and recovery.',
          'Keep a timeline, record evidence handling, preserve original files, contain affected systems and document recovery decisions.',
          'Prepare an incident timeline.\nRecord timestamps, source and actions taken.'),
        const SizedBox(height: 20),
        const _Heading('CYBERSECURITY TOOLKIT'),
        const Text('A curated directory of established tools. Install them separately from their official sources and use them only in systems and labs you are authorized to assess.',
          style: TextStyle(color: Colors.white60, fontSize: 12, height: 1.4)),
        const SizedBox(height: 9),
        const _ToolTile(Icons.travel_explore, 'Nmap', 'Network inventory and service discovery',
          'Map devices and services in your own lab or an explicitly authorized network. Start with a small isolated test network and document the approved scope.',
          'https://nmap.org/book/man.html', 'Network discovery'),
        const _ToolTile(Icons.wifi_tethering, 'Wireshark', 'Network protocol analyzer',
          'Capture and inspect traffic from your own device or lab to understand DNS, TCP, TLS and troubleshooting. Captures may contain private data; protect them.',
          'https://www.wireshark.org/docs/', 'Traffic analysis'),
        const _ToolTile(Icons.web, 'OWASP ZAP', 'Web application security testing proxy',
          'Learn passive analysis and test intentionally vulnerable training applications or your own development app. Do not scan public websites without permission.',
          'https://www.zaproxy.org/getting-started/', 'Web security'),
        const _ToolTile(Icons.http, 'Burp Suite Community', 'Web request inspection and manual testing',
          'Inspect requests and responses while learning how web applications work. Use a local demo app or an authorized test environment.',
          'https://portswigger.net/burp/documentation', 'Web security'),
        const _ToolTile(Icons.health_and_safety, 'Lynis', 'Linux security auditing',
          'Review configuration and hardening recommendations on Linux systems you own or administer. Review suggested changes before applying them.',
          'https://cisofy.com/documentation/lynis/', 'System hardening'),
        const _ToolTile(Icons.code, 'Ghidra', 'Software reverse engineering framework',
          'Study program structure and analyze software samples you are permitted to inspect. Use offline training samples and respect software licenses.',
          'https://ghidra-sre.org/', 'Reverse engineering'),
        const _ToolTile(Icons.science, 'Metasploit Framework', 'Penetration-testing framework',
          'Understand vulnerability validation in deliberately vulnerable virtual machines and isolated training labs. Never target systems without explicit authorization.',
          'https://docs.metasploit.com/', 'Authorized lab testing'),
        const _ToolTile(Icons.password, 'John the Ripper', 'Offline password-audit utility',
          'Learn password policy auditing using sample hashes created for training or hashes you are explicitly authorized to audit. Never attempt access to other people’s accounts.',
          'https://www.openwall.com/john/doc/', 'Password auditing'),
        const _ToolTile(Icons.phone_android, 'Kali NetHunter Rootless', 'Kali Linux environment for supported Android devices',
          'Provides a Kali userland on supported Android devices without rooting. It is installed separately and does not turn this app into Kali Linux.',
          'https://www.kali.org/docs/nethunter/nethunter-rootless/', 'Android environment'),
        const SizedBox(height: 20),
        const _Heading('GUIDED PRACTICE LABS'),
        const Text('Complete exercises in your own environment. Progress remains on this screen while it is open.',
          style: TextStyle(color: Colors.white60, fontSize: 12)),
        const SizedBox(height: 8),
        ...List.generate(labs.length, (i) {
          final lab = labs[i];
          final done = completed.contains(i);
          return Card(
            color: _panel,
            margin: const EdgeInsets.only(bottom: 8),
            child: ExpansionTile(
              leading: Icon(done ? Icons.check_circle : Icons.science_outlined, color: done ? Colors.greenAccent : _blue),
              title: Text(lab[0], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              subtitle: Text(done ? 'Completed' : lab[1], style: const TextStyle(color: Colors.white60, fontSize: 11)),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                Align(alignment: Alignment.centerLeft, child: Text(lab[1], style: const TextStyle(color: Colors.white70, fontSize: 12))),
                const SizedBox(height: 10),
                Align(alignment: Alignment.centerLeft, child: SelectableText(lab[2], style: const TextStyle(color: Colors.white, height: 1.6, fontSize: 12))),
                const SizedBox(height: 10),
                _notice(Icons.lock_outline, 'Safety boundary', lab[3], Colors.orangeAccent),
                OutlinedButton.icon(
                  onPressed: () => setState(() { if (done) { completed.remove(i); } else { completed.add(i); } }),
                  icon: Icon(done ? Icons.undo : Icons.check_circle_outline),
                  label: Text(done ? 'Mark incomplete' : 'Mark lab complete')),
              ],
            ),
          );
        }),
        const SizedBox(height: 20),
        const _Heading('KNOWLEDGE CHECK'),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(18)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Question ' + (questionIndex + 1).toString() + ' of ' + questions.length.toString(),
              style: const TextStyle(color: _blue, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text(q[0], style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            ...List.generate(3, (i) => SizedBox(width: double.infinity, child: Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: OutlinedButton(onPressed: answered ? null : () => answer(i), child: Align(alignment: Alignment.centerLeft, child: Text(q[i + 1]))),
            ))),
            if (answered) ...[
              Text(q[5], style: const TextStyle(color: Colors.greenAccent, fontSize: 12)),
              const SizedBox(height: 8),
              FilledButton(onPressed: () => setState(() {
                if (questionIndex < questions.length - 1) { questionIndex++; answered = false; }
                else { questionIndex = 0; score = 0; answered = false; }
              }), child: Text(questionIndex == questions.length - 1 ? 'Restart quiz' : 'Next question')),
            ],
          ]),
        ),
        const SizedBox(height: 20),
        const _Heading('KALI LINUX ON ANDROID'),
        _notice(Icons.phone_android, 'Kali NetHunter Rootless',
          'Kali NetHunter Rootless provides a Kali environment on supported Android devices without rooting. It is a separate installation, not embedded in AI NEXUS 10K. Check the official instructions and device requirements.',
          _blue),
        const SizedBox(height: 8),
        const SelectableText('Official guide: https://www.kali.org/docs/nethunter/nethunter-rootless/',
          style: TextStyle(color: _blue, height: 1.5)),
        const SizedBox(height: 16),
        const SizedBox(height: 20),
        const TermuxIntegrationSection(),
        const SizedBox(height: 16),
        _notice(Icons.info_outline, 'Current capability',
          'This section provides offline lessons, safe command examples, guided exercises and a knowledge quiz. It does not install Kali, run remote commands or scan networks. Future hands-on tools must be authorized and safely isolated.',
          Colors.orangeAccent),
      ],
    );
  }

  Widget _metric(String label, String value, IconData icon) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(15)),
    child: Row(children: [
      Icon(icon, color: _blue), const SizedBox(width: 9),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 9, color: Colors.white54)),
      ])),
    ]),
  );
}

class _ToolTile extends StatelessWidget {
  final IconData icon;
  final String name, purpose, description, docs, category;
  const _ToolTile(this.icon, this.name, this.purpose, this.description, this.docs, this.category);

  @override
  Widget build(BuildContext context) => Card(
    color: _panel,
    margin: const EdgeInsets.only(bottom: 8),
    child: ExpansionTile(
      leading: CircleAvatar(
        backgroundColor: const Color(0xFF1E3A5F),
        child: Icon(icon, color: _blue),
      ),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      subtitle: Text('$category · $purpose',
        style: const TextStyle(color: Colors.white60, fontSize: 11)),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      children: [
        Align(alignment: Alignment.centerLeft,
          child: Text(description, style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.5))),
        const SizedBox(height: 8),
        Align(alignment: Alignment.centerLeft,
          child: SelectableText('Official documentation: $docs',
            style: const TextStyle(color: _blue, fontSize: 11))),
      ],
    ),
  );
}

class _Heading extends StatelessWidget {
  final String text;
  const _Heading(this.text);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.1, fontSize: 13)),
  );
}

class _Lesson extends StatelessWidget {
  final IconData icon;
  final String title, summary, details, examples;
  const _Lesson(this.icon, this.title, this.summary, this.details, this.examples);
  @override
  Widget build(BuildContext context) => Card(
    color: _panel,
    margin: const EdgeInsets.only(bottom: 8),
    child: ExpansionTile(
      leading: Icon(icon, color: _blue),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
      subtitle: Text(summary, style: const TextStyle(color: Colors.white60, fontSize: 11)),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        Text(details, style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.5)),
        const SizedBox(height: 10),
        Container(width: double.infinity, padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: const Color(0xFF080D19), borderRadius: BorderRadius.circular(10)),
          child: SelectableText(examples, style: const TextStyle(color: _blue, fontFamily: 'monospace', fontSize: 11, height: 1.5))),
      ],
    ),
  );
}

Widget _notice(IconData icon, String title, String body, Color accent) => Container(
  padding: const EdgeInsets.all(15),
  decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(16),
    border: Border.all(color: accent.withValues(alpha: .28))),
  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Icon(icon, color: accent, size: 23), const SizedBox(width: 12),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 5),
      Text(body, style: const TextStyle(color: Colors.white70, height: 1.45, fontSize: 12)),
    ])),
  ]),
);
