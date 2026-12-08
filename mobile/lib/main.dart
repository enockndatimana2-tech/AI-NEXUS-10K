
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'nexus_api.dart';
import 'auth_page.dart';
import 'plugin_hub_page.dart';
import 'terminal_bridge_page.dart';
import 'legal_page.dart';
import 'language_support.dart';
import 'biometric_settings_page.dart';

void main() {
  runApp(const AINexusApp());
}

const Color nexusBlue = Color(0xFF38BDF8);
const Color nexusPurple = Color(0xFF8B5CF6);

class AINexusApp extends StatelessWidget {
  const AINexusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: NexusLanguage.locale,
      builder: (context, locale, _) => MaterialApp(
      locale: locale,
      supportedLocales: NexusLanguage.supported.keys.map((code) => Locale(code)),
      debugShowCheckedModeBanner: false,
      title: 'AI NEXUS 10K',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF080D19),
        colorScheme: ColorScheme.fromSeed(
          seedColor: nexusBlue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    ));
  }
}

class NexusHome extends StatefulWidget {
  final String email;
  final VoidCallback onLogout;
  const NexusHome({super.key, required this.email, required this.onLogout});

  @override
  State<NexusHome> createState() => _NexusHomeState();
}

class _NexusHomeState extends State<NexusHome> {
  int selectedIndex = 0;

  late final pages = [
    DashboardPage(onNavigate: (index) => setState(() => selectedIndex = index)),
    const ChatPage(),
    const ToolsPage(),
    const PluginHubPage(),
    ProfilePage(email: widget.email, onLogout: widget.onLogout),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'AI NEXUS 10K',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        backgroundColor: const Color(0xFF080D19),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.circle, color: Colors.green, size: 12),
          ),
        ],
      ),
      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF111827),
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: NexusLanguage.text(context, 'home'),
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat),
            label: NexusLanguage.text(context, 'chat'),
          ),
          NavigationDestination(
            icon: Icon(Icons.build_outlined),
            selectedIcon: Icon(Icons.build),
            label: NexusLanguage.text(context, 'tools'),
          ),
          NavigationDestination(
            icon: Icon(Icons.extension_outlined),
            selectedIcon: Icon(Icons.extension),
            label: NexusLanguage.text(context, 'plugins'),
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: NexusLanguage.text(context, 'profile'),
          ),
        ],
      ),
    );
  }
}

class DashboardPage extends StatefulWidget {
  final ValueChanged<int> onNavigate;
  const DashboardPage({super.key, required this.onNavigate});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final api = NexusApi();
  bool loading = true;
  bool backendOnline = false;
  String? error;
  int integrationCount = 0;
  int discoveryCount = 0;
  int usageCount = 0;
  List<Map<String, dynamic>> recentActivity = [];
  DateTime? lastChecked;

  @override
  void initState() {
    super.initState();
    api.recordEvent('dashboard.opened');
    refreshDashboard();
  }

  @override
  void dispose() {
    api.close();
    super.dispose();
  }

  Future<void> refreshDashboard() async {
    setState(() { loading = true; error = null; });
    try {
      final health = await api.health();
      var registered = <Map<String, dynamic>>[];
      var discovered = <Map<String, dynamic>>[];
      if (health) {
        final results = await Future.wait([
          api.integrations(),
          api.candidates(),
          api.myUsage(),
        ]);
        registered = results[0] as List<Map<String, dynamic>>;
        discovered = results[1] as List<Map<String, dynamic>>;
        final usage = results[2] as Map<String, dynamic>;
        usageCount = usage['total_events'] as int? ?? 0;
        recentActivity = (usage['last_7_days'] as List? ?? const [])
            .cast<Map<String, dynamic>>();
      }
      if (!mounted) return;
      setState(() {
        backendOnline = health;
        integrationCount = registered.length;
        discoveryCount = discovered.length;
        lastChecked = DateTime.now();
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        backendOnline = false;
        error = e.toString().replaceFirst('Exception: ', '');
        lastChecked = DateTime.now();
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: refreshDashboard,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF312E81), Color(0xFF075985), Color(0xFF0F172A)],
              ),
              border: Border.all(color: nexusBlue.withValues(alpha: 0.35)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  const Icon(Icons.auto_awesome, size: 30, color: nexusBlue),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: backendOnline ? Colors.green.withValues(alpha: .18) : Colors.orange.withValues(alpha: .18),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.circle, size: 8, color: backendOnline ? Colors.greenAccent : Colors.orangeAccent),
                      const SizedBox(width: 7),
                      Text(loading ? 'CHECKING' : backendOnline ? 'SYSTEM ONLINE' : 'BACKEND OFFLINE',
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: .7)),
                    ]),
                  ),
                ]),
                const SizedBox(height: 20),
                const Text('COMMAND CENTER', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
                const SizedBox(height: 7),
                const Text('Your AI workspace, integrations and platform health in one place.',
                  style: TextStyle(color: Colors.white70, height: 1.4)),
                const SizedBox(height: 18),
                Row(children: [
                  FilledButton.icon(
                    onPressed: () => widget.onNavigate(1),
                    icon: const Icon(Icons.chat_bubble_outline),
                    label: const Text('Open AI Chat'),
                    style: FilledButton.styleFrom(backgroundColor: nexusBlue, foregroundColor: const Color(0xFF07111F)),
                  ),
                  const SizedBox(width: 10),
                  IconButton(
                    tooltip: 'Refresh system status',
                    onPressed: loading ? null : refreshDashboard,
                    icon: const Icon(Icons.refresh, color: Colors.white),
                  ),
                ]),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Row(children: [
            const Expanded(child: Text('SYSTEM OVERVIEW', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Colors.white70))),
            if (lastChecked != null)
              Text('Checked ${TimeOfDay.fromDateTime(lastChecked!).format(context)}',
                style: const TextStyle(fontSize: 11, color: Colors.white38)),
          ]),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.65,
            children: [
              _DashboardMetric(icon: Icons.cloud_done, label: 'Backend API',
                value: loading ? 'Checking' : backendOnline ? 'Online' : 'Offline',
                detail: 'Health endpoint', accent: backendOnline ? Colors.greenAccent : Colors.orangeAccent),
              _DashboardMetric(icon: Icons.hub, label: 'AI Registry',
                value: loading ? '—' : integrationCount.toString(),
                detail: 'Registered services', accent: nexusBlue),
              _DashboardMetric(icon: Icons.travel_explore, label: 'Discovery',
                value: loading ? '—' : discoveryCount.toString(),
                detail: 'Catalog candidates', accent: nexusPurple),
              _DashboardMetric(icon: Icons.speed, label: 'My Activity',
                value: loading ? '—' : usageCount.toString(), detail: 'Recorded account events', accent: Colors.amberAccent),
            ],
          ),
          if (error != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: const Color(0xFF3B241B), borderRadius: BorderRadius.circular(14)),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.warning_amber, color: Colors.orangeAccent),
                const SizedBox(width: 10),
                Expanded(child: Text(error!, style: const TextStyle(color: Colors.white70, fontSize: 12))),
              ]),
            ),
          ],
          if (!loading && recentActivity.isNotEmpty) ...[
            const SizedBox(height: 22),
            const Text('ACTIVITY · LAST 7 DAYS', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Colors.white70)),
            const SizedBox(height: 8),
            ...recentActivity.take(5).map((item) => Card(
              color: const Color(0xFF111827),
              child: ListTile(
                dense: true,
                leading: const Icon(Icons.bolt, color: nexusBlue),
                title: Text(item['event_type']?.toString() ?? 'Activity'),
                trailing: Text((item['count'] ?? 0).toString(), style: const TextStyle(fontWeight: FontWeight.bold, color: nexusBlue)),
              ),
            )),
          ],
          const SizedBox(height: 24),
          const Text('QUICK ACCESS', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Colors.white70)),
          const SizedBox(height: 12),
          _DashboardAction(icon: Icons.forum_outlined, title: 'AI Assistant',
            subtitle: 'Start a conversation', onTap: () => widget.onNavigate(1)),
          _DashboardAction(icon: Icons.extension_outlined, title: 'Integrations Hub',
            subtitle: 'Explore registered AI services and discovery', onTap: () => widget.onNavigate(2)),
          _DashboardAction(icon: Icons.person_outline, title: 'Plugin Marketplace',
            subtitle: 'Install AI capabilities and manage plugin settings', onTap: () => widget.onNavigate(3)),
          _DashboardAction(icon: Icons.person_outline, title: 'Account & Platform',
            subtitle: 'View your account area', onTap: () => widget.onNavigate(4)),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF111827),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white10),
            ),
            child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.insights, color: nexusBlue, size: 26),
              SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('LIVE OPERATIONS', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: .6)),
                SizedBox(height: 5),
                Text('Dashboard figures and the seven-day activity summary are read from your account and the backend registry. Detailed trend charts can be added as the analytics service grows.',
                  style: TextStyle(color: Colors.white60, fontSize: 12, height: 1.45)),
              ])),
            ]),
          ),
        ],
      ),
    );
  }
}

class _DashboardMetric extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String detail;
  final Color accent;

  const _DashboardMetric({required this.icon, required this.label, required this.value,
    required this.detail, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Row(children: [
          Icon(icon, color: accent, size: 19),
          const Spacer(),
          Container(width: 6, height: 6, decoration: BoxDecoration(color: accent, shape: BoxShape.circle)),
        ]),
        Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
          Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white38, fontSize: 9)),
        ]),
      ]),
    );
  }
}

class _DashboardAction extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _DashboardAction({required this.icon, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF111827),
      margin: const EdgeInsets.only(bottom: 9),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(backgroundColor: const Color(0xFF1E3A5F), child: Icon(icon, color: nexusBlue)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 11)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.white38),
      ),
    );
  }
}

class FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const FeatureCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: (MediaQuery.of(context).size.width - 52) / 2,
      child: Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: nexusBlue, size: 30),
            const SizedBox(height: 14),
            Text(title, style: const TextStyle(
              fontWeight: FontWeight.bold,
            )),
            const SizedBox(height: 5),
            Text(subtitle, style: const TextStyle(
              color: Colors.white60,
              fontSize: 12,
            )),
          ],
        ),
      ),
    );
  }
}

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final api = NexusApi();
  final stt.SpeechToText speech = stt.SpeechToText();
  final FlutterTts tts = FlutterTts();
  final controller = TextEditingController();
  final messages = <Map<String, String>>[
    {'role': 'assistant', 'content': 'Welcome to AI NEXUS 10K. Ask me anything.'},
  ];
  bool sending = false;
  bool speechAvailable = false;
  bool voiceInitialized = false;
  bool listening = false;
  bool voiceReplies = false;
  String selectedMode = 'general';
  String? error;

  Future<bool> _initializeVoice() async {
    if (voiceInitialized) return speechAvailable;
    voiceInitialized = true;
    try {
      final available = await speech.initialize(
        onStatus: (_) {
          if (mounted) setState(() => listening = speech.isListening);
        },
        onError: (speechError) {
          if (mounted) setState(() => error = speechError.errorMsg);
        },
      );
      if (mounted) {
        setState(() => speechAvailable = available);
      } else {
        speechAvailable = available;
      }
      return available;
    } catch (_) {
      if (mounted) setState(() => speechAvailable = false);
      return false;
    }
  }

  Future<void> _toggleListening() async {
    if (speech.isListening) {
      await speech.stop();
      if (mounted) setState(() => listening = false);
      return;
    }
    if (!await _initializeVoice()) {
      if (mounted) {
        setState(() => error = 'Voice input is unavailable. Check microphone permission and Android speech services.');
      }
      return;
    }
    try {
      await speech.listen(onResult: (result) {
        if (!mounted) return;
        final words = result.recognizedWords;
        controller.value = TextEditingValue(
          text: words,
          selection: TextSelection.collapsed(offset: words.length),
        );
        setState(() {});
      });
      if (mounted) setState(() => listening = speech.isListening);
    } catch (e) {
      if (mounted) setState(() => error = 'Voice input failed: $e');
    }
  }

  Future<void> sendMessage() async {
    final text = controller.text.trim();
    if (text.isEmpty || sending) return;
    controller.clear();
    setState(() {
      messages.add({'role': 'user', 'content': text});
      sending = true;
      error = null;
    });
    try {
      api.recordEvent('chat.sent');
      final requestMessages = messages.length > 30
          ? messages.sublist(messages.length - 30)
          : messages;
      final answer = await api.chat(requestMessages, mode: selectedMode);
      if (!mounted) return;
      setState(() {
        messages.add({'role': 'assistant', 'content': answer});
        sending = false;
      });
      if (voiceReplies) {
        try {
          await tts.setSpeechRate(0.48);
          await tts.speak(answer);
        } catch (_) {}
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.toString().replaceFirst('Exception: ', '');
        sending = false;
      });
    }
  }

  @override
  void dispose() {
    speech.stop().then<void>((_) {}, onError: (_) {});
    tts.stop().then<void>((_) {}, onError: (_) {});
    controller.dispose();
    api.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 12, 8),
        child: Row(children: [
          const Expanded(
            child: Text('NEXUS AI ASSISTANT',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selectedMode,
              dropdownColor: const Color(0xFF172033),
              style: const TextStyle(color: nexusBlue, fontSize: 13),
              items: const [
                DropdownMenuItem(value: 'general', child: Text('General')),
                DropdownMenuItem(value: 'research', child: Text('Research')),
                DropdownMenuItem(value: 'coding', child: Text('Coding')),
                DropdownMenuItem(value: 'writing', child: Text('Writing')),
                DropdownMenuItem(value: 'tutor', child: Text('Tutor')),
                DropdownMenuItem(value: 'cybersecurity', child: Text('Kali & CyberSec')),
              ],
              onChanged: sending ? null : (value) {
                if (value != null) setState(() => selectedMode = value);
              },
            ),
          ),
          IconButton(
            tooltip: voiceReplies ? 'Turn off spoken replies' : 'Turn on spoken replies',
            onPressed: () => setState(() => voiceReplies = !voiceReplies),
            icon: Icon(voiceReplies ? Icons.volume_up : Icons.volume_off, color: voiceReplies ? nexusBlue : Colors.white54),
          ),
          IconButton(
            tooltip: 'New conversation',
            onPressed: sending ? null : () => setState(() {
              messages
                ..clear()
                ..add({'role': 'assistant', 'content': 'New conversation started. How can I help?'});
              error = null;
            }),
            icon: const Icon(Icons.add_comment_outlined),
          ),
        ]),
      ),
      Expanded(child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: messages.length + (sending ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == messages.length) {
            return const Padding(padding: EdgeInsets.all(12), child: Row(children: [
              SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
              SizedBox(width: 12), Text('NEXUS is thinking...', style: TextStyle(color: Colors.white60)),
            ]));
          }
          final item = messages[index];
          final isUser = item['role'] == 'user';
          return Align(
            alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.84),
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: isUser ? const Color(0xFF164E75) : const Color(0xFF172033),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(item['content'] ?? ''),
            ),
          );
        },
      )),
      if (error != null) Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Text(error!, style: const TextStyle(color: Colors.orangeAccent)),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
        child: Row(children: [
          Expanded(child: TextField(
            controller: controller,
            minLines: 1,
            maxLines: 4,
            enabled: !sending,
            decoration: InputDecoration(
              hintText: 'Ask NEXUS anything...',
              filled: true,
              fillColor: const Color(0xFF172033),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
            ),
            onSubmitted: (_) => sendMessage(),
          )),
          IconButton(
            tooltip: listening ? 'Stop voice input' : 'Speak your message',
            onPressed: sending ? null : _toggleListening,
            icon: Icon(listening ? Icons.mic : Icons.mic_none, color: listening ? Colors.redAccent : nexusBlue),
          ),
          const SizedBox(width: 4),
          IconButton.filled(
            onPressed: sending ? null : sendMessage,
            icon: const Icon(Icons.send),
          ),
        ]),
      ),
    ]);
  }
}

class ToolsPage extends StatefulWidget {
  const ToolsPage({super.key});
  @override
  State<ToolsPage> createState() => _ToolsPageState();
}
class _ToolsPageState extends State<ToolsPage> {
  final api = NexusApi();
  final searchController = TextEditingController();
  List<Map<String, dynamic>> integrations = [];
  List<Map<String, dynamic>> candidates = [];
  bool loading = true;
  String? error;
  @override
  void initState() { super.initState(); load(); }
  @override
  void dispose() { searchController.dispose(); api.close(); super.dispose(); }
  Future<void> load({String query = ''}) async {
    if (query.trim().isNotEmpty) api.recordEvent('integration.search');
    setState(() { loading = true; error = null; });
    try {
      final values = await Future.wait([api.integrations(query: query), api.candidates(query: query)]);
      if (!mounted) return;
      setState(() { integrations = values[0]; candidates = values[1]; loading = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() { error = e.toString().replaceFirst('Exception: ', ''); loading = false; });
    }
  }
  @override
  Widget build(BuildContext context) {
    final entries = [...integrations.map((item) => {...item, '_source': 'Registry'}), ...candidates.map((item) => {...item, '_source': 'Discovery'})];
    return Column(children: [
      Card(
        color: const Color(0xFF172033),
        margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
        child: ListTile(
          leading: const Icon(Icons.terminal, color: nexusBlue),
          title: const Text('Kali / Termux Terminal', style: TextStyle(fontWeight: FontWeight.bold)),
          subtitle: const Text('Connect securely to the local Termux bridge on this phone.'),
          trailing: const Icon(Icons.arrow_forward_ios, size: 14),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const TerminalBridgePage()),
          ),
        ),
      ),
      Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 8), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('AI INTEGRATION HUB', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6), const Text('Browse the live registry and curated AI service catalog.', style: TextStyle(color: Colors.white60)),
        const SizedBox(height: 12), TextField(controller: searchController, onSubmitted: (value) => load(query: value), decoration: InputDecoration(
          hintText: 'Search AI services...', prefixIcon: const Icon(Icons.search), filled: true, fillColor: const Color(0xFF172033),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          suffixIcon: IconButton(icon: const Icon(Icons.arrow_forward), onPressed: () => load(query: searchController.text)),
        )), const SizedBox(height: 8),
        Row(children: [Text('${integrations.length} registered', style: const TextStyle(color: nexusBlue)), const SizedBox(width: 14), Text('${candidates.length} discovery candidates', style: const TextStyle(color: Colors.white60))]),
      ])),
      if (loading) const Expanded(child: Center(child: CircularProgressIndicator()))
      else if (error != null) Expanded(child: Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.cloud_off, size: 42, color: Colors.orangeAccent), const SizedBox(height: 12), Text(error!, textAlign: TextAlign.center),
        const SizedBox(height: 12), FilledButton.icon(onPressed: () => load(query: searchController.text), icon: const Icon(Icons.refresh), label: const Text('Retry')),
      ]))))
      else if (entries.isEmpty) const Expanded(child: Center(child: Text('No AI services found. Try another search.')))
      else Expanded(child: RefreshIndicator(onRefresh: () => load(query: searchController.text), child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 16), itemCount: entries.length,
        itemBuilder: (context, index) {
          final item = entries[index];
          final caps = (item['capabilities'] as List? ?? const []).join(' • ');
          return Card(color: const Color(0xFF172033), child: ListTile(
            leading: CircleAvatar(backgroundColor: const Color(0xFF312E81), child: Icon(item['_source'] == 'Registry' ? Icons.hub : Icons.auto_awesome, color: nexusBlue)),
            title: Text(item['name']?.toString() ?? 'Unnamed service', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Padding(padding: const EdgeInsets.only(top: 5), child: Text('${item['provider'] ?? ''} • ${item['category'] ?? ''}\\n${item['description'] ?? ''}\\n${caps}', maxLines: 4, overflow: TextOverflow.ellipsis)),
            isThreeLine: true, trailing: Chip(label: Text(item['_source'] as String, style: const TextStyle(fontSize: 10))),
            onTap: () => showModalBottomSheet(context: context, backgroundColor: const Color(0xFF111827), builder: (_) => Padding(padding: const EdgeInsets.all(22), child: Wrap(runSpacing: 10, children: [
              Text(item['name']?.toString() ?? 'AI service', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text(item['description']?.toString() ?? ''), Text('Provider: ${item['provider'] ?? 'Unknown'}'), Text('Category: ${item['category'] ?? 'Uncategorized'}'),
              Text('Status: ${item['status'] ?? item['verification'] ?? 'listed'}'),
              if (item['docs_url'] != null) SelectableText('Documentation: ${item['docs_url']}'),
              const Text('Catalog entries are not live provider connections.', style: TextStyle(color: Colors.orangeAccent)),
            ]))),
          ));
        },
      )))
    ]);
  }
}

class ProfilePage extends StatelessWidget {
  final String email;
  final VoidCallback onLogout;
  const ProfilePage({super.key, required this.email, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const CircleAvatar(radius: 45, backgroundColor: Color(0xFF312E81),
            child: Icon(Icons.person, size: 48)),
          const SizedBox(height: 18),
          Text(NexusLanguage.text(context, 'account'), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
          const SizedBox(height: 8),
          SelectableText(email, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 24),
          const Chip(avatar: Icon(Icons.verified_user, color: nexusBlue), label: Text(NexusLanguage.text(context, 'signed_in'))),
          const SizedBox(height: 18),
          const NexusLanguagePicker(),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const BiometricSettingsPage()),
            ),
            icon: const Icon(Icons.fingerprint),
            label: const Text('Biometric unlock & security'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const LegalHubPage()),
            ),
            icon: const Icon(Icons.policy_outlined),
            label: Text(NexusLanguage.text(context, 'legal')),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(onPressed: onLogout, icon: const Icon(Icons.logout), label: Text(NexusLanguage.text(context, 'sign_out'))),
        ]),
      ),
    );
  }
}
