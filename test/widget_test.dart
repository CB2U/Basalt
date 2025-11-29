import 'package:basalt/src/features/vault/application/vault_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:basalt/main.dart';
import 'package:basalt/src/features/vault/data/storage_service.dart';
import 'package:basalt/src/features/vault/domain/note_model.dart';

class FakeStorageService implements StorageService {
  @override
  Future<List<Note>> scanVault(String path) async => [];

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
    expect(find.text('Select a note to view'), findsOneWidget);
    expect(find.text('Basalt'), findsOneWidget);
  });
}
