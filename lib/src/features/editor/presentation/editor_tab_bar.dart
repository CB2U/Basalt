import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:basalt/src/features/editor/application/tab_manager.dart';

class EditorTabBar extends ConsumerWidget {
  const EditorTabBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tabState = ref.watch(tabManagerProvider);
    
    return Container(
      height: 40,
      color: Theme.of(context).colorScheme.surface,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: tabState.tabs.length,
        itemBuilder: (context, index) {
          final tab = tabState.tabs[index];
          final isActive = index == tabState.activeIndex;
          
          return InkWell(
            onTap: () => ref.read(tabManagerProvider.notifier).setActive(index),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: isActive ? Theme.of(context).colorScheme.surfaceContainerHighest : null,
                border: Border(
                  right: BorderSide(color: Theme.of(context).dividerColor, width: 0.5),
                  top: isActive ? BorderSide(color: Theme.of(context).colorScheme.primary, width: 2) : BorderSide.none,
                ),
              ),
              child: Row(
                children: [
                  Text(
                    p.basename(tab.path),
                    style: TextStyle(
                      color: isActive ? Theme.of(context).colorScheme.onSurface : Theme.of(context).colorScheme.onSurfaceVariant,
                      fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => ref.read(tabManagerProvider.notifier).closeTab(tab.path),
                    child: Icon(
                      Icons.close,
                      size: 16,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
