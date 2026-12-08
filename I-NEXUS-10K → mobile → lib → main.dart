import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

const Color nexusBackground = Color(0xFF080D18);
const Color nexusCard = Color(0xFF121B2B);
const Color nexusBlue = Color(0xFF397BFF);
const Color nexusText = Color(0xFFF4F7FF);
const Color nexusMuted = Color(0xFF9BAAC2);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI NEXUS 10K',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: nexusBackground,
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

  final List<Widget> pages = const [
    DashboardPage(),
    ChatPage(),
    VoicePage(),
    ToolsPage(),
    AccountPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: selectedIndex,
          children: pages,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: nexusCard,
        indicatorColor: nexusBlue.withValues(alpha: 0.25),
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
            icon: Icon(Icons.chat_outlined),
            selectedIcon: Icon(Icons.chat),
            label: 'Chat',
          ),
          NavigationDestination(
            icon: Icon(Icons.mic_none),
            selectedIcon: Icon(Icons.mic),
            label: 'Voice',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view),
            label: 'Tools',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Account',
          ),
        ],
      ),
    );
  }
}

class NexusHeader extends StatelessWidget {
  const NexusHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: nexusBlue,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.auto_awesome,
            color: Colors.white,
            size: 26,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'AI NEXUS 10K',
                style: TextStyle(
                  color: nexusText,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Your intelligent AI platform',
                style: TextStyle(
                  color: nexusMuted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        const Icon(
          Icons.notifications_none,
          color: nexusText,
          size: 27,
        ),
      ],
    );
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const NexusHeader(),
        const SizedBox(height: 30),
        const Text(
          'Welcome to your AI world.',
          style: TextStyle(
            color: nexusText,
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Explore intelligent tools and possibilities.',
          style: TextStyle(color: nexusMuted),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFF1756C9),
                Color(0xFF542DB8),
              ],
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.auto_awesome, size: 34),
              SizedBox(height: 18),
              Text(
                'MEET YOUR AI ASSISTANT',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Think smarter. Create faster. Discover more.',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Your AI journey starts here.',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        const Text(
          'Explore AI Features',
          style: TextStyle(
            color: nexusText,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 15),
        const FeatureCard(
          icon: Icons.chat_bubble_outline,
          title: 'AI Chat',
          description: 'Ask questions and explore ideas.',
        ),
        const FeatureCard(
          icon: Icons.mic_none,
          title: 'Voice Assistant',
          description: 'Explore voice assistant capabilities.',
        ),
        const FeatureCard(
          icon: Icons.build_outlined,
          title: 'Smart Tools',
          description: 'Discover useful productivity tools.',
        ),
        const FeatureCard(
          icon: Icons.cloud_outlined,
          title: 'AI API Integration',
          description: 'Connect an AI service through a secure backend.',
        ),
        const SizedBox(height: 18),
        const Text(
          'Platform Status',
          style: TextStyle(
            color: nexusText,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        const StatusCard(),
      ],
    );
  }
}

class FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const FeatureCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: nexusCard,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          Icon(icon, color: nexusBlue, size: 30),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: nexusText,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(
                    color: nexusMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward_ios,
            color: nexusMuted,
            size: 15,
          ),
        ],
      ),
    );
  }
}

class StatusCard extends StatelessWidget {
  const StatusCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: nexusCard,
        borderRadius: BorderRadius.circular(17),
      ),
      child: const Row(
        children: [
          Icon(Icons.check_circle, color: Colors.greenAccent),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Application interface loaded',
              style: TextStyle(color: nexusText),
            ),
          ),
          Text(
            'Ready',
            style: TextStyle(color: Colors.greenAccent),
          ),
        ],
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
  final TextEditingController controller = TextEditingController();

  final List<Map<String, String>> messages = [
    {
      'role': 'assistant',
      'text': 'Hello! Welcome to AI NEXUS 10K. How can I help you today?',
    },
  ];

  void sendMessage() {
    final text = controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      messages.add({'role': 'user', 'text': text});
      messages.add({
        'role': 'assistant',
        'text':
            'Your message has been received. Connect an AI API to enable intelligent responses.',
      });
      controller.clear();
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(20),
          child: NexusHeader(),
        ),
        const Padding(
          padding: EdgeInsets.all(12),
          child: Text(
            'AI CHAT',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: nexusText,
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: messages.length,
            itemBuilder: (context, index) {
              final message = messages[index];
              final isUser = message['role'] == 'user';

              return Align(
                alignment:
                    isUser ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 290),
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: isUser ? nexusBlue : nexusCard,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    message['text']!,
                    style: const TextStyle(color: nexusText),
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  onSubmitted: (_) => sendMessage(),
                  decoration: InputDecoration(
                    hintText: 'Ask AI NEXUS anything...',
                    filled: true,
                    fillColor: nexusCard,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 9),
              IconButton.filled(
                onPressed: sendMessage,
                icon: const Icon(Icons.send),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class VoicePage extends StatelessWidget {
  const VoicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.graphic_eq,
              size: 65,
              color: nexusBlue,
            ),
            const SizedBox(height: 25),
            const Text(
              'NEXUS VOICE',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: nexusText,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Your voice assistant interface. Speech recognition and spoken AI responses will be added in the next development stage.',
              textAlign: TextAlign.center,
              style: TextStyle(color: nexusMuted),
            ),
            const SizedBox(height: 30),
            FilledButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Voice engine integration is coming next.',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.mic),
              label: const Text('Activate Voice'),
            ),
          ],
        ),
      ),
    );
  }
}

class ToolsPage extends StatelessWidget {
  const ToolsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: const [
        NexusHeader(),
        SizedBox(height: 30),
        Text(
          'SMART TOOLS',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: nexusText,
          ),
        ),
        SizedBox(height: 10),
        Text(
          'Your productivity workspace.',
          style: TextStyle(color: nexusMuted),
        ),
        SizedBox(height: 25),
        FeatureCard(
          icon: Icons.edit_note,
          title: 'AI Writing',
          description: 'Writing assistant integration planned.',
        ),
        FeatureCard(
          icon: Icons.translate,
          title: 'AI Translator',
          description: 'Translation service integration planned.',
        ),
        FeatureCard(
          icon: Icons.summarize,
          title: 'AI Summarizer',
          description: 'Text summarization integration planned.',
        ),
        FeatureCard(
          icon: Icons.code,
          title: 'Code Assistant',
          description: 'AI coding assistant integration planned.',
        ),
        FeatureCard(
          icon: Icons.lightbulb_outline,
          title: 'Idea Generator',
          description: 'Creative idea generation integration planned.',
        ),
      ],
    );
  }
}

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const NexusHeader(),
        const SizedBox(height: 40),
        const CircleAvatar(
          radius: 42,
          backgroundColor: nexusBlue,
          child: Icon(Icons.person, size: 45),
        ),
        const SizedBox(height: 15),
        const Center(
          child: Text(
            'AI NEXUS USER',
            style: TextStyle(
              color: nexusText,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Center(
          child: Text(
            'Guest account',
            style: TextStyle(color: nexusMuted),
          ),
        ),
        const SizedBox(height: 35),
        const FeatureCard(
          icon: Icons.person_outline,
          title: 'User Profile',
          description: 'Account profile interface.',
        ),
        const FeatureCard(
          icon: Icons.security,
          title: 'Security',
          description: 'Account security settings.',
        ),
        const FeatureCard(
          icon: Icons.settings_outlined,
          title: 'Settings',
          description: 'Application preferences.',
        ),
        const FeatureCard(
          icon: Icons.info_outline,
          title: 'About AI NEXUS',
          description: 'AI NEXUS 10K Android application.',
        ),
      ],
    );
  }
}
