import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../application/tab_manager.dart';

class CommandPalette extends ConsumerStatefulWidget {
  const CommandPalette({super.key});

  @override
  ConsumerState<CommandPalette> createState() => _CommandPaletteState();
}

class _CommandPaletteState extends ConsumerState<CommandPalette> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  final List<Map<String, dynamic>> _actions = [
    {
      'label': 'Close Active Tab',
      'action': (WidgetRef ref, BuildContext context) {
        final activeTab = ref.read(tabManagerProvider).activeTab;
        if (activeTab != null) {
          ref.read(tabManagerProvider.notifier).closeTab(activeTab.path);
        }
      }
    },
    // Add more actions here later
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _actions.where((action) {
      return (action['label'] as String).toLowerCase().contains(_query);
    }).toList();

    return Dialog(
      child: Container(
        width: 500,
        height: 400,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Type a command...',
                prefixIcon: Icon(Icons.terminal),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  _query = value.toLowerCase();
                });
              },
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final action = filtered[index];
                  return ListTile(
                    title: Text(action['label'] as String),
                    onTap: () {
                      Navigator.pop(context);
                      (action['action'] as Function)(ref, context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
