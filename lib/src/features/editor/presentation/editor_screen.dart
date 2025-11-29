import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EditorScreen extends ConsumerWidget {
  final String filePath;
  final String initialContent;
  final String vaultPath;

  const EditorScreen({
    super.key,
    required this.filePath,
    required this.initialContent,
    required this.vaultPath,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(filePath.split('/').last),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(initialContent),
        ),
      ),
    );
  }
}
