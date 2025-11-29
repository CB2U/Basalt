import 'package:basalt/src/features/editor/application/tab_manager.dart';
import 'package:basalt/src/features/editor/presentation/loading_indicator.dart';
import 'package:basalt/src/features/vault/application/vault_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class VaultSidebar extends ConsumerWidget {
  const VaultSidebar({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notesAsync = ref.watch(vaultNotesProvider);
    final activePath = ref.watch(tabManagerProvider).activeTab?.path;

    return notesAsync.when(
      data: (notes) {
        if (notes.isEmpty) {
          return const Center(child: Text('No notes in vault'));
        }
        return ListView.builder(
          itemCount: notes.length,
          itemBuilder: (context, index) {
            final note = notes[index];
            return ListTile(
              title: Text(note.path.split('/').last),
              leading: const Icon(Icons.article),
              dense: true,
              selected: note.path == activePath,
              onTap: () {
                ref.read(tabManagerProvider.notifier).openFile(note.path, note.content);
              },
            );
          },
        );
      },
      loading: () => const LoadingIndicator(),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }
}
