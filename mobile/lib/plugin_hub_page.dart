import 'package:flutter/material.dart';
import 'nexus_api.dart';

class PluginHubPage extends StatefulWidget {
  const PluginHubPage({super.key});
  @override
  State<PluginHubPage> createState() => _PluginHubPageState();
}

class _PluginHubPageState extends State<PluginHubPage> with SingleTickerProviderStateMixin {
  final api = NexusApi();
  final search = TextEditingController();
  late final tabs = TabController(length: 3, vsync: this);
  List<Map<String, dynamic>> all = [];
  bool loading = true;
  bool busy = false;
  String? error;

  List<Map<String, dynamic>> get installed => all.where((p) => p['installed'] == true).toList();
  List<Map<String, dynamic>> get available => all.where((p) => p['installed'] != true).toList();

  @override
  void initState() { super.initState(); load(); }

  @override
  void dispose() { search.dispose(); tabs.dispose(); api.close(); super.dispose(); }

  Future<void> load({String query = ''}) async {
    setState(() { loading = true; error = null; });
    try {
      final data = await api.plugins(query: query);
      if (!mounted) return;
      setState(() { all = (data['items'] as List).cast<Map<String, dynamic>>(); loading = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() { error = e.toString().replaceFirst('Exception: ', ''); loading = false; });
    }
  }

  Future<void> install(Map<String, dynamic> plugin) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await api.installPlugin(plugin['id'].toString());
      await load(query: search.text);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(plugin['name'].toString() + ' added.')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally { if (mounted) setState(() => busy = false); }
  }

  Future<void> uninstall(Map<String, dynamic> plugin) async {
    if (busy) return;
    setState(() => busy = true);
    try { await api.uninstallPlugin(plugin['id'].toString()); await load(query: search.text); }
    catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()))); }
    finally { if (mounted) setState(() => busy = false); }
  }

  Future<void> setEnabled(Map<String, dynamic> plugin, bool enabled) async {
    try { await api.updatePluginSettings(plugin['id'].toString(), enabled: enabled); await load(query: search.text); }
    catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()))); }
  }

  Future<void> showSettings(Map<String, dynamic> plugin) async {
    var enabled = plugin['enabled'] == true;
    await showModalBottomSheet<void>(
      context: context, isScrollControlled: true, backgroundColor: const Color(0xFF111827),
      builder: (sheetContext) => StatefulBuilder(builder: (context, setSheetState) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(plugin['name'].toString(), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(plugin['description'].toString(), style: const TextStyle(color: Colors.white70)),
            const Divider(height: 28),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Enable plugin'),
              subtitle: const Text('Turn this plugin on or off for your account.'),
              value: enabled,
              onChanged: (value) => setSheetState(() => enabled = value),
            ),
            const SizedBox(height: 10),
            _statusNote(plugin),
            const SizedBox(height: 18),
            SizedBox(width: double.infinity, child: FilledButton(
              onPressed: () async { Navigator.pop(sheetContext); await setEnabled(plugin, enabled); },
              child: const Text('Save plugin settings'),
            )),
          ]),
        ),
      )),
    );
  }

  Widget _statusNote(Map<String, dynamic> plugin) {
    final ready = plugin['adapter_status'] == 'ready' && plugin['connection_required'] != true;
    final message = ready
      ? 'Ready: this capability is available in the current backend.'
      : plugin['connection_required'] == true
        ? 'Connection required: this catalog entry is not connected yet. Provider authorization must be completed before it can run.'
        : 'Not active yet: this capability is listed, but its backend adapter still needs implementation.';
    return Container(
      width: double.infinity, padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: ready ? const Color(0xFF12352B) : const Color(0xFF3B2B17), borderRadius: BorderRadius.circular(12)),
      child: Text(message, style: const TextStyle(fontSize: 12, height: 1.4)),
    );
  }

  Widget _pluginCard(Map<String, dynamic> plugin, {required bool showInstall}) {
    final ready = plugin['adapter_status'] == 'ready' && plugin['connection_required'] != true;
    final isInstalled = plugin['installed'] == true;
    final caps = (plugin['capabilities'] as List? ?? const []).join(' · ');
    return Card(
      color: const Color(0xFF172033), margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            CircleAvatar(backgroundColor: const Color(0xFF312E81), child: Icon(ready ? Icons.extension : Icons.extension_outlined, color: const Color(0xFF38BDF8))),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(plugin['name'].toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(plugin['category'].toString() + ' · ' + plugin['provider'].toString(), style: const TextStyle(color: Colors.white54, fontSize: 10)),
            ])),
            Chip(label: Text(ready ? 'READY' : 'NOT CONNECTED', style: const TextStyle(fontSize: 9)), visualDensity: VisualDensity.compact),
          ]),
          const SizedBox(height: 9),
          Text(plugin['description'].toString(), style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.4)),
          const SizedBox(height: 6),
          Text(caps, style: const TextStyle(color: Color(0xFF38BDF8), fontSize: 10)),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: Text(!isInstalled ? 'Not installed' : (plugin['enabled'] == true ? 'Installed · Enabled' : 'Installed · Disabled'), style: const TextStyle(color: Colors.white54, fontSize: 11))),
            if (showInstall)
              FilledButton.tonal(onPressed: busy ? null : () => install(plugin), child: const Text('Add plugin'))
            else ...[
              TextButton(onPressed: () => showSettings(plugin), child: const Text('Settings')),
              IconButton(onPressed: busy ? null : () => uninstall(plugin), icon: const Icon(Icons.delete_outline, color: Colors.orangeAccent)),
            ],
          ]),
          if (isInstalled && !ready) _statusNote(plugin),
        ]),
      ),
    );
  }

  Widget _list(List<Map<String, dynamic>> items, {required bool showInstall, required String empty}) {
    if (items.isEmpty) return Center(child: Text(empty, style: const TextStyle(color: Colors.white54)));
    return RefreshIndicator(
      onRefresh: () => load(query: search.text),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 20),
        itemCount: items.length,
        itemBuilder: (_, index) => _pluginCard(items[index], showInstall: showInstall),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('PLUGIN MARKETPLACE', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          const Text('Install and manage AI capabilities and connected services.', style: TextStyle(color: Colors.white60)),
          const SizedBox(height: 10),
          TextField(
            controller: search, onSubmitted: (value) => load(query: value),
            decoration: InputDecoration(
              hintText: 'Search plugins and capabilities', prefixIcon: const Icon(Icons.search),
              filled: true, fillColor: const Color(0xFF172033),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              suffixIcon: IconButton(icon: const Icon(Icons.search), onPressed: () => load(query: search.text)),
            ),
          ),
          const SizedBox(height: 8),
          Text('10,000 plugin capacity target · ' + all.length.toString() + ' catalog entries currently listed', style: const TextStyle(color: Color(0xFF38BDF8), fontSize: 11)),
          TabBar(controller: tabs, isScrollable: true, tabs: const [Tab(text: 'Marketplace'), Tab(text: 'Installed'), Tab(text: 'Plugin settings')]),
        ]),
      ),
      if (loading)
        const Expanded(child: Center(child: CircularProgressIndicator()))
      else if (error != null)
        Expanded(child: Center(child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.cloud_off, size: 42, color: Colors.orangeAccent),
            const SizedBox(height: 10), Text(error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton.icon(onPressed: () => load(query: search.text), icon: const Icon(Icons.refresh), label: const Text('Retry')),
          ]),
        )))
      else
        Expanded(child: TabBarView(controller: tabs, children: [
          _list(available, showInstall: true, empty: 'No matching plugins.'),
          _list(installed, showInstall: false, empty: 'You have not installed any plugins yet.'),
          _list(installed, showInstall: false, empty: 'Install a plugin to manage its settings.'),
        ])),
    ]);
  }
}
