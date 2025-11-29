import 'package:basalt/src/features/vault/data/storage_service.dart';
import 'package:basalt/src/features/vault/domain/note_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _vaultPathKey = 'vault_path';

final sharedPreferencesProvider =
    FutureProvider<SharedPreferences>((ref) async {
  return await SharedPreferences.getInstance();
});

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

final vaultPathProvider = StateNotifierProvider<VaultPathNotifier, String?>((ref) {
  final sharedPreferences = ref.watch(sharedPreferencesProvider).asData?.value;
  return VaultPathNotifier(sharedPreferences);
});

class VaultPathNotifier extends StateNotifier<String?> {
  VaultPathNotifier(this._sharedPreferences) : super(null) {
    state = _sharedPreferences?.getString(_vaultPathKey);
  }

  final SharedPreferences? _sharedPreferences;

  void setPath(String path) {
    state = path;
    _sharedPreferences?.setString(_vaultPathKey, path);
  }
}

final vaultNotesProvider = FutureProvider<List<Note>>((ref) async {
  final vaultPath = ref.watch(vaultPathProvider);
  if (vaultPath == null) {
    return [];
  }
  final storageService = ref.watch(storageServiceProvider);
  return storageService.scanVault(vaultPath);
});

// TODO: Add provider for watch events
