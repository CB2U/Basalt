import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../application/tab_manager.dart';
import 'editor_screen.dart';
import 'editor_tab_bar.dart';
import 'quick_switcher.dart';
import 'command_palette.dart';

class TabbedEditorView extends ConsumerWidget {
  final String vaultPath;

  const TabbedEditorView({super.key, required this.vaultPath});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tabState = ref.watch(tabManagerProvider);
    final activeTab = tabState.activeTab;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyO, control: true): () {
          showDialog(
            context: context,
            builder: (context) => const QuickSwitcher(),
          );
        },
        const SingleActivator(LogicalKeyboardKey.keyP, control: true): () {
          showDialog(
            context: context,
            builder: (context) => const CommandPalette(),
          );
        },
      },
      child: Focus(
        autofocus: true,
        child: Column(
          children: [
            const EditorTabBar(),
            Expanded(
              child: activeTab == null
                  ? Center(
                      child: Text(
                        'Select a file to edit',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    )
                  : EditorScreen(
                      key: ValueKey(activeTab.path),
                      tab: activeTab,
                      vaultPath: vaultPath,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
