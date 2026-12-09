
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'nexus_api.dart';
import 'auth_page.dart';
import 'plugin_hub_page.dart';
import 'security_lab_page.dart';

void main() {
  runApp(const AINexusApp());
}

const Color nexusBlue = Color(0xFF38BDF8);
const Color nexusPurple = Color(0xFF8B5CF6);

class AINexusApp extends StatelessWidget {
  const AINexusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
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
    );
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
    const SecurityLabPage(),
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
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wideLayout = constraints.maxWidth >= 840;
          final workspace = Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: wideLayout ? 1200 : double.infinity,
              ),
              child: IndexedStack(index: selectedIndex, children: pages),
            ),
          );
          if (!wideLayout) return workspace;
          return Row(
            children: [
              NavigationRail(
                backgroundColor: const Color(0xFF111827),
                selectedIndex: selectedIndex,
                labelType: NavigationRailLabelType.all,
                onDestinationSelected: (index) =>
                    setState(() => selectedIndex = index),
                destinations: const [
                  NavigationRailDestination(
                    icon: Icon(Icons.dashboard_outlined),
                    selectedIcon: Icon(Icons.dashboard),
                    label: Text('Home'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.chat_bubble_outline),
                    selectedIcon: Icon(Icons.chat),
                    label: Text('Chat'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.build_outlined),
                    selectedIcon: Icon(Icons.build),
                    label: Text('Tools'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.extension_outlined),
                    selectedIcon: Icon(Icons.extension),
                    label: Text('Plugins'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.person_outline),
                    selectedIcon: Icon(Icons.person),
                    label: Text('Profile'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.security_outlined),
                    selectedIcon: Icon(Icons.security),
                    label: Text('Security'),
                  ),
                ],
              ),
              const VerticalDivider(width: 1, thickness: 1),
              Expanded(child: workspace),
            ],
          );
        },
      ),
      bottomNavigationBar: MediaQuery.sizeOf(context).width < 840
          ? NavigationBar(
              backgroundColor: const Color(0xFF111827),
              selectedIndex: selectedIndex,
              labelBehavior: MediaQuery.sizeOf(context).width < 400
                  ? NavigationDestinationLabelBehavior.onlyShowSelected
                  : NavigationDestinationLabelBehavior.alwaysShow,
              onDestinationSelected: (index) =>
                  setState(() => selectedIndex = index),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.chat_bubble_outline),
                  selectedIcon: Icon(Icons.chat),
                  label: 'Chat',
                ),
                NavigationDestination(
                  icon: Icon(Icons.build_outlined),
                  selectedIcon: Icon(Icons.build),
                  label: 'Tools',
                ),
                NavigationDestination(
                  icon: Icon(Icons.extension_outlined),
                  selectedIcon: Icon(Icons.extension),
                  label: 'Plugins',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'Profile',
                ),
                NavigationDestination(
                  icon: Icon(Icons.security_outlined),
                  selectedIcon: Icon(Icons.security),
                  label: 'Security',
                ),
              ],
            )
          : null,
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
        usageCount = (results[2] as Map<String, dynamic>)['total_events'] as int? ?? 0;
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
          LayoutBuilder(builder: (context, gridConstraints) => GridView.count(
            crossAxisCount: gridConstraints.maxWidth >= 700 ? 4 : 2,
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
          )),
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
          _DashboardAction(icon: Icons.security_outlined, title: 'Cybersecurity & Kali Linux',
            subtitle: 'Learn ethical security testing and defensive skills', onTap: () => widget.onNavigate(5)),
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
                Text('Dashboard figures are read from the backend registry. Request analytics and historical charts will appear when event tracking is added to the server.',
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
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(children: [
            Icon(icon, color: accent, size: 19),
            const Spacer(),
            Flexible(
              child: Text(value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ]),
          const SizedBox(height: 7),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11)),
          Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white38, fontSize: 9)),
        ],
      ),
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
      width: double.infinity,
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
  final controller = TextEditingController();
  final messages = <Map<String, String>>[
    {'role': 'assistant', 'content': 'Welcome to AI NEXUS 10K. Ask me anything.'},
  ];
  bool sending = false;
  String? error;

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
      final answer = await api.chat(messages);
      if (!mounted) return;
      setState(() {
        messages.add({'role': 'assistant', 'content': answer});
        sending = false;
      });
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
    controller.dispose();
    api.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      const Padding(
        padding: EdgeInsets.all(16),
        child: Text('NEXUS AI ASSISTANT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19)),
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
              constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width >= 840 ? 720 : MediaQuery.sizeOf(context).width * 0.84),
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: isUser ? const Color(0xFF164E75) : const Color(0xFF172033),
                borderRadius: BorderRadius.circular(16),
              ),
              child: isUser
                  ? Text(item['content'] ?? '')
                  : MarkdownBody(
                      data: (item['content'] ?? '').replaceAll(
                        RegExp(r'<br\s*/?>', caseSensitive: false),
                        ' • ',
                      ),
                      selectable: true,
                      styleSheet: MarkdownStyleSheet.fromTheme(
                        Theme.of(context),
                      ).copyWith(
                        p: const TextStyle(color: Colors.white70, height: 1.45),
                        h1: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                        h2: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold),
                        h3: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                        strong: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        code: const TextStyle(
                          color: nexusBlue,
                          fontFamily: 'monospace',
                          backgroundColor: Color(0xFF0B1220),
                        ),
                        codeblockDecoration: BoxDecoration(
                          color: const Color(0xFF0B1220),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        tableBorder: TableBorder.all(color: Colors.white24),
                        tableHead: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        tableBody: const TextStyle(color: Colors.white70),
                      ),
                    ),
            ),
          );
        },
      )),
      if (error != null) Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Text(error!, style: const TextStyle(color: Colors.orangeAccent)),
      ),
      SafeArea(
        top: false,
        child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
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
          const SizedBox(width: 8),
          IconButton.filled(
            onPressed: sending ? null : sendMessage,
            icon: const Icon(Icons.send),
          ),
        ]),
        ),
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
      Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 8), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('AI INTEGRATION HUB', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6), const Text('Browse the live registry and curated AI service catalog.', style: TextStyle(color: Colors.white60)),
        const SizedBox(height: 12), TextField(controller: searchController, onSubmitted: (value) => load(query: value), decoration: InputDecoration(
          hintText: 'Search AI services...', prefixIcon: const Icon(Icons.search), filled: true, fillColor: const Color(0xFF172033),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          suffixIcon: IconButton(icon: const Icon(Icons.arrow_forward), onPressed: () => load(query: searchController.text)),
        )), const SizedBox(height: 8),
        Wrap(spacing: 14, runSpacing: 6, children: [Text('${integrations.length} live registry records', style: const TextStyle(color: nexusBlue)), Text('${candidates.length} catalog candidates', style: const TextStyle(color: Colors.white60))]),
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
            subtitle: Padding(padding: const EdgeInsets.only(top: 5), child: Text('${item['provider'] ?? ''} • ${item['category'] ?? ''}\n${item['description'] ?? ''}\n${caps}', maxLines: 4, overflow: TextOverflow.ellipsis)),
            isThreeLine: true, trailing: Chip(label: Text(item['_source'] as String, style: const TextStyle(fontSize: 10))),
            onTap: () => showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: const Color(0xFF111827), builder: (sheetContext) => SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(22), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(item['name']?.toString() ?? 'AI service', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Text(item['description']?.toString() ?? '', style: const TextStyle(height: 1.5, color: Colors.white70)),
              const SizedBox(height: 16),
              Text('Provider: ${item['provider'] ?? 'Unknown'}'),
              const SizedBox(height: 8),
              Text('Category: ${item['category'] ?? 'Uncategorized'}'),
              const SizedBox(height: 8),
              Text('Source: ${item['_source']}'),
              const SizedBox(height: 8),
              Text('Status: ${item['status'] ?? item['verification'] ?? 'listed'}'),
              if (item['docs_url'] != null) ...[const SizedBox(height: 12), SelectableText('Documentation: ${item['docs_url']}')],
              const SizedBox(height: 16),
              const Text('Catalog entries are not live provider connections. Add the provider credentials and a supported backend adapter before using this service.', style: TextStyle(color: Colors.orangeAccent, height: 1.4)),
              const SizedBox(height: 12),
              Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () => Navigator.pop(sheetContext), child: const Text('Close'))),
            ])))),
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
          const Text('YOUR ACCOUNT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
          const SizedBox(height: 8),
          SelectableText(email, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 24),
          const Chip(avatar: Icon(Icons.verified_user, color: nexusBlue), label: Text('Verified session')),
          const SizedBox(height: 18),
          OutlinedButton.icon(onPressed: onLogout, icon: const Icon(Icons.logout), label: const Text('Sign out')),
        ]),
      ),
    );
  }
}
