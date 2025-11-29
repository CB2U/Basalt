import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:basalt/src/features/editor/presentation/home_screen.dart';
import 'package:basalt/src/features/editor/presentation/editor_screen.dart';
import 'package:basalt/src/features/vault/data/storage_service.dart';
import 'package:basalt/src/features/vault/domain/note_model.dart';
import 'package:basalt/src/shared/theme/app_theme.dart';

// Fake implementation
class FakeStorageService implements StorageService {
  @override
  Future<String?> getVaultPath() async => '/tmp/test_vault';

  @override
  Future<List<Note>> scanVault(String path) async {
    return [
      Note(path: '/tmp/test_vault/Note1.md', content: '# Note 1', lastModified: DateTime.now(), links: []),
      Note(path: '/tmp/test_vault/Note2.md', content: '# Note 2', lastModified: DateTime.now(), links: []),
    ];
  }

  @override
  Future<void> saveNote(String path, String content) async {}

  @override
  Future<String?> findImage(String vaultPath, String filename) async => null;
}

void main() {
  testWidgets('HomeScreen lists notes and navigates to editor', (WidgetTester tester) async {
    final mockStorage = FakeStorageService();

    await tester.pumpWidget(ProviderScope(
      overrides: [
        storageServiceProvider.overrideWithValue(mockStorage),
      ],
      child: MaterialApp(
        theme: AppTheme.oledDarkTheme,
        home: const HomeScreen(),
      ),
    ));

    // Wait for FutureProvider to resolve
    await tester.pumpAndSettle();

    // Open drawer to see files
    await tester.dragFrom(const Offset(0, 100), const Offset(300, 0));
    await tester.pumpAndSettle();

    // Verify notes are listed
    expect(find.text('Note1.md'), findsOneWidget);
    expect(find.text('Note2.md'), findsOneWidget);

    // Tap a note
    await tester.tap(find.text('Note1.md'));
    await tester.pumpAndSettle();

    // Verify EditorScreen is pushed
    expect(find.byType(EditorScreen), findsOneWidget);
    expect(find.text('# Note 1'), findsOneWidget);
  });
}
