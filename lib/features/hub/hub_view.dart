import 'package:flutter/material.dart';

// Sample data, held in memory. Replace with calls to your Odoo API.
const _sections = <String, (IconData, String, List<(String, String)>)>{
  'Business profiles': (Icons.business, 'Contact', [
    ('Northline Interiors', 'Office fit-outs'),
    ('Ledger & Co', 'Bookkeeping'),
  ]),
  'Jobs': (Icons.work_outline, 'Apply', [
    ('Sales manager', 'Northline Interiors, full time'),
    ('Junior accountant', 'Ledger & Co, hybrid'),
  ]),
  'Tenders': (Icons.description_outlined, 'Express interest', [
    ('Supply of 200 laptops', 'Closes January 29, 2027'),
    ('Annual cleaning contract', 'Closes February 12, 2027'),
  ]),
};

class HubView extends StatelessWidget {
  const HubView({super.key});

  void _open(BuildContext context, Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Business hub')),
        body: ListView(
          padding: const EdgeInsets.only(bottom: 100),
          children: [
            for (final s in _sections.entries)
              ListTile(
                leading: Icon(s.value.$1),
                title: Text(s.key),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _open(context, _ListPage(s.key)),
              ),
            ListTile(
              leading: const Icon(Icons.chat_bubble_outline),
              title: const Text('Messages'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _open(context, const _ChatPage()),
            ),
          ],
        ),
      );
}

class _ListPage extends StatelessWidget {
  const _ListPage(this.name);
  final String name;

  @override
  Widget build(BuildContext context) {
    final (_, action, rows) = _sections[name]!;
    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: ListView(children: [
        for (final r in rows)
          ListTile(
            title: Text(r.$1),
            subtitle: Text(r.$2),
            trailing: TextButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Demo only, nothing was sent'))),
              child: Text(action),
            ),
          ),
      ]),
    );
  }
}

final _messages = <String>['Hello, can you send a quote for 20 chairs?'];

class _ChatPage extends StatefulWidget {
  const _ChatPage();
  @override
  State<_ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<_ChatPage> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _send() {
    if (_input.text.trim().isEmpty) return;
    setState(() => _messages.add(_input.text.trim()));
    _input.clear();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Messages (demo)')),
        body: SafeArea(
          child: Column(children: [
            Expanded(
              child: ListView(children: [
                for (final m in _messages) ListTile(title: Text(m)),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                controller: _input,
                onSubmitted: (_) => _send(),
                decoration: InputDecoration(
                  hintText: 'Write a message',
                  suffixIcon: IconButton(
                      icon: const Icon(Icons.send), onPressed: _send),
                ),
              ),
            ),
          ]),
        ),
      );
}
