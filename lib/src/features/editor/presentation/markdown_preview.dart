import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../vault/data/storage_service.dart';

// Provider for StorageService (simplified for this context)
final storageServiceProvider = Provider((ref) => StorageService());

class MarkdownPreview extends ConsumerWidget {
  final String content;
  final String vaultPath;

  const MarkdownPreview({
    super.key,
    required this.content,
    required this.vaultPath,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Markdown(
      data: content,
      imageBuilder: (uri, title, alt) {
        // Handle local images from vault
        return FutureBuilder<String?>(
          future: ref.read(storageServiceProvider).findImage(vaultPath, uri.toString()),
          builder: (context, snapshot) {
            if (snapshot.hasData && snapshot.data != null) {
              return Image.file(File(snapshot.data!));
            }
            return const Icon(Icons.broken_image);
          },
        );
      },
      checkboxBuilder: (value) {
        return Checkbox(
          value: value,
          onChanged: (newValue) {
            // Interactive checkbox logic would go here
            // For now, it's just visual in read mode
          },
        );
      },
      styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
        checkbox: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
