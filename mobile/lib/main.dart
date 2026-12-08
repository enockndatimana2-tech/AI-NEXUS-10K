
import 'package:flutter/material.dart';
import 'nexus_api.dart';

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
      home: const NexusHome(),
    );
  }
}

class NexusHome extends StatefulWidget {
  const NexusHome({super.key});

  @override
  State<NexusHome> createState() => _NexusHomeState();
}

class _NexusHomeState extends State<NexusHome> {
  int selectedIndex = 0;

  final pages = const [
    DashboardPage(),
    ChatPage(),
    ToolsPage(),
    ProfilePage(),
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
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                colors: [Color(0xFF312E81), Color(0xFF075985)],
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.auto_awesome, size: 42),
                SizedBox(height: 18),
                Text(
                  'WELCOME TO NEXUS',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Your intelligent digital assistant.',
                  style: TextStyle(fontSize: 15),
                ),
                SizedBox(height: 16),
                Text(
                  'THINK • CREATE • INNOVATE',
                  style: TextStyle(
                    color: Colors.white70,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'Your AI Workspace',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          const Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FeatureCard(
                icon: Icons.chat,
                title: 'AI Chat',
                subtitle: 'Talk with AI',
              ),
              FeatureCard(
                icon: Icons.mic,
                title: 'Voice AI',
                subtitle: 'Voice assistant',
              ),
              FeatureCard(
                icon: Icons.build,
                title: 'Smart Tools',
                subtitle: 'Explore tools',
              ),
              FeatureCard(
                icon: Icons.security,
                title: 'Security',
                subtitle: 'Account services',
              ),
            ],
          ),
          const SizedBox(height: 28),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFF111827),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white12),
            ),
            child: const Row(
              children: [
                Icon(Icons.bolt, color: nexusBlue, size: 32),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'NEXUS ENGINE',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Interface ready. AI connection pending.',
                        style: TextStyle(color: Colors.white60),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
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
          const SizedBox(width: 8),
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
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 45,
              backgroundColor: Color(0xFF312E81),
              child: Icon(Icons.person, size: 48),
            ),
            const SizedBox(height: 18),
            const Text(
              'NEXUS USER',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Account registration will be connected to the backend.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white60),
            ),
            const SizedBox(height: 24),
            const Chip(
              avatar: Icon(Icons.verified_user, color: nexusBlue),
              label: Text('AI NEXUS 10K'),
            ),
          ],
        ),
      ),
    );
  }
}
