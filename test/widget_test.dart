import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:basalt/main.dart';
import 'package:basalt/src/features/editor/presentation/home_screen.dart';
import 'package:basalt/src/features/vault/data/storage_service.dart';
import 'package:basalt/src/features/vault/domain/note_model.dart';

class FakeStorageService implements StorageService {
  @override
  Future<String?> getVaultPath() async => '/tmp/test_vault';

  @override
  Future<List<Note>> scanVault(String path) async => [];
  
  @override
  Future<void> saveNote(String path, String content) async {}

  @override
  Future<String?> findImage(String vaultPath, String filename) async => null;
}

void main() {
  testWidgets('Basalt app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(ProviderScope(
      overrides: [
        storageServiceProvider.overrideWithValue(FakeStorageService()),
      ],
      child: const BasaltApp(),
    ));
    
    // Wait for async providers
    await tester.pumpAndSettle();

    // Verify that our app title is present
    expect(find.text('Select a file to edit'), findsOneWidget);
    expect(find.text('Basalt'), findsOneWidget);
  });
}
