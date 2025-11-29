import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import '../../../shared/theme/app_theme.dart';
import '../../vault/data/storage_service.dart';
import '../../vault/domain/note_model.dart';
import '../../settings/presentation/settings_screen.dart';
import '../../settings/data/settings_service.dart';
import '../application/tab_manager.dart';
import 'tabbed_editor_view.dart';

final storageServiceProvider = Provider((ref) => StorageService());

final vaultPathProvider = FutureProvider<String?>((ref) async {
  // First check if we have a persisted path
  final settings = ref.watch(settingsServiceProvider);
  final lastPath = settings['lastVaultPath'] as String?;
  if (lastPath != null) {
    // Verify it still exists
    if (await Directory(lastPath).exists()) {
      return lastPath;
    }
  }
  // Fallback to default
  return ref.read(storageServiceProvider).getVaultPath();
});

final notesProvider = FutureProvider<List<Note>>((ref) async {
  final path = await ref.watch(vaultPathProvider.future);
  if (path == null) return [];
  return ref.read(storageServiceProvider).scanVault(path);
});

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notesAsync = ref.watch(notesProvider);
    final vaultPathAsync = ref.watch(vaultPathProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Basalt'),
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
      drawer: Drawer(
        backgroundColor: Theme.of(context).colorScheme.surface,
        child: Column(
          children: [
            const DrawerHeader(
              child: Center(
                child: Text('Files', style: TextStyle(color: Colors.white)),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.folder_open),
              title: const Text('Open Folder'),
              onTap: () async {
                Navigator.pop(context);
                final path = await ref.read(storageServiceProvider).getVaultPath();
                if (path != null) {
                  await ref.read(settingsServiceProvider.notifier).updateLastVaultPath(path);
                  ref.refresh(vaultPathProvider);
                }
              },
            ),
            const Divider(),
            Expanded(
              child: notesAsync.when(
                data: (notes) {
                  if (notes.isEmpty) {
                    return const Center(child: Text('No notes found'));
                  }
                  return ListView.builder(
                    itemCount: notes.length,
                    itemBuilder: (context, index) {
                      final note = notes[index];
                      return ListTile(
                        leading: const Icon(Icons.description),
                        title: Text(p.basename(note.path)),
                        dense: true,
                        onTap: () {
                          Navigator.pop(context); // Close drawer
                          ref.read(tabManagerProvider.notifier).openFile(note.path, note.content);
                        },
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, stack) => Center(child: Text('Error: $err')),
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Settings'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SettingsScreen()),
                );
              },
            ),
          ],
        ),
      ),
      body: vaultPathAsync.when(
        data: (vaultPath) => vaultPath != null 
            ? TabbedEditorView(vaultPath: vaultPath)
            : Center(child: Text('Open a folder to start', style: Theme.of(context).textTheme.bodyMedium)),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final vaultPath = await ref.read(vaultPathProvider.future);
          if (vaultPath != null && context.mounted) {
            _showCreateNoteDialog(context, ref, vaultPath);
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _showCreateNoteDialog(BuildContext context, WidgetRef ref, String vaultPath) async {
    final controller = TextEditingController();
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Note'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Filename (e.g. MyNote)'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final filename = controller.text;
              if (filename.isNotEmpty) {
                final fullPath = p.join(vaultPath, '$filename.md');
                final content = '# $filename\n';
                await ref.read(storageServiceProvider).saveNote(fullPath, content);
                if (context.mounted) {
                  Navigator.pop(context);
                  ref.refresh(notesProvider);
                  ref.read(tabManagerProvider.notifier).openFile(fullPath, content);
                }
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}
