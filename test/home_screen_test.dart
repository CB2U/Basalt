import 'package:basalt/src/features/vault/application/vault_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:basalt/src/features/editor/presentation/home_screen.dart';
import 'package:basalt/src/features/vault/data/storage_service.dart';
import 'package:basalt/src/features/vault/domain/note_model.dart';
import 'package:basalt/src/shared/theme/app_theme.dart';

// Fake implementation
class FakeStorageService implements StorageService {
  @override
  Future<List<Note>> scanVault(String path) async {
    return [
      Note(path: '/tmp/test_vault/Note1.md', content: '# Note 1', lastModified: DateTime.now(), links: []),
      Note(path: '/tmp/test_vault/Note2.md', content: '# Note 2', lastModified: DateTime.now(), links: []),
    ];
  }

  @override
  Stream<void> watchVault(String vaultPath) {
    return Stream.empty();
  }

  @override
  Future<List<Note>> refreshVault(String vaultPath) {
    return scanVault(vaultPath);
  }
}

void main() {
  testWidgets('HomeScreen lists notes', (WidgetTester tester) async {
    final mockStorage = FakeStorageService();
    final container = ProviderContainer(
      overrides: [
        storageServiceProvider.overrideWithValue(mockStorage),
      ],
    );

    // Set a vault path
    container.read(vaultPathProvider.notifier).setPath('/tmp/test_vault');

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.oledDarkTheme,
          home: const HomeScreen(),
        ),
      ),
    );

    // Wait for FutureProvider to resolve
    await tester.pumpAndSettle();

    // Open drawer to see files
    await tester.dragFrom(const Offset(0, 100), const Offset(300, 0));
    await tester.pumpAndSettle();

    // Verify notes are listed
    expect(find.text('Note1.md'), findsOneWidget);
    expect(find.text('Note2.md'), findsOneWidget);
  });
}
