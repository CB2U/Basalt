import 'dart:io';
import 'package:basalt/src/features/vault/application/vault_service.dart';
import 'package:basalt/src/features/vault/presentation/refresh_button.dart';
import 'package:basalt/src/features/vault/presentation/vault_sidebar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_selector/file_selector.dart';

import '../../settings/presentation/settings_screen.dart';


class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Basalt'),
        backgroundColor: Theme.of(context).colorScheme.surface,
        actions: [
          if (!kIsWeb && Platform.isAndroid) const RefreshButton(),
        ],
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
                final path = await getDirectoryPath();
                if (path != null) {
                  ref.read(vaultPathProvider.notifier).setPath(path);
                }
              },
            ),
            const Divider(),
            const Expanded(
              child: VaultSidebar(),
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
      body: const Center(child: Text('Select a note to view')),
    );
  }
}

