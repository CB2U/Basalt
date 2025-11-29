import 'dart:io';

import 'package:basalt/src/features/editor/application/editor_view_state.dart';
import 'package:basalt/src/features/editor/application/tab_manager.dart';
import 'package:basalt/src/features/vault/application/vault_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CommandPalette extends ConsumerStatefulWidget {
  const CommandPalette({super.key});

  @override
  ConsumerState<CommandPalette> createState() => _CommandPaletteState();
}

class _CommandPaletteState extends ConsumerState<CommandPalette> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final actions = _actions(context, ref);
    final filtered = actions.where((action) {
      return action.label.toLowerCase().contains(_query);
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
                    title: Text(action.label),
                    onTap: () {
                      Navigator.pop(context);
                      action.run();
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

  List<_CommandAction> _actions(BuildContext context, WidgetRef ref) {
    final isMobile = !kIsWeb && (Platform.isAndroid || Platform.isIOS);
    final layout = ref.read(previewLayoutProvider);
    return [
      _CommandAction(
        label: 'Toggle Preview Pane',
        run: () => _togglePreview(ref, isMobile, layout),
      ),
      _CommandAction(
        label: 'Close Active Tab',
        run: () => ref.read(tabManagerProvider.notifier).closeActiveTab(),
      ),
      _CommandAction(
        label: 'Sync Now',
        run: () async {
          ref.refresh(vaultNotesProvider);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Sync requested')),
          );
        },
      ),
    ];
  }

  void _togglePreview(WidgetRef ref, bool isMobile, PreviewLayout layout) {
    final notifier = ref.read(previewLayoutProvider.notifier);
    if (isMobile) {
      notifier.state =
          layout == PreviewLayout.previewOnly ? PreviewLayout.editorOnly : PreviewLayout.previewOnly;
    } else {
      notifier.state = layout == PreviewLayout.split ? PreviewLayout.editorOnly : PreviewLayout.split;
    }
  }
}

class _CommandAction {
  final String label;
  final VoidCallback run;

  _CommandAction({required this.label, required this.run});
}
