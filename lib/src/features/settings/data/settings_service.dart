import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService extends StateNotifier<Map<String, dynamic>> {
  SettingsService() : super({'autoSaveInterval': 30, 'tabSize': 2, 'maxTabs': 10}) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    state = {
      'autoSaveInterval': prefs.getInt('autoSaveInterval') ?? 30,
      'tabSize': prefs.getInt('tabSize') ?? 2,
      'maxTabs': prefs.getInt('maxTabs') ?? 10,
      'lastVaultPath': prefs.getString('lastVaultPath'),
    };
  }

  Future<void> updateAutoSaveInterval(int seconds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('autoSaveInterval', seconds);
    state = {...state, 'autoSaveInterval': seconds};
  }

  Future<void> updateTabSize(int size) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('tabSize', size);
    state = {...state, 'tabSize': size};
  }

  Future<void> updateMaxTabs(int count) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('maxTabs', count);
    state = {...state, 'maxTabs': count};
  }

  Future<void> updateLastVaultPath(String? path) async {
    final prefs = await SharedPreferences.getInstance();
    if (path != null) {
      await prefs.setString('lastVaultPath', path);
    } else {
      await prefs.remove('lastVaultPath');
    }
    state = {...state, 'lastVaultPath': path};
  }
}

final settingsServiceProvider = StateNotifierProvider<SettingsService, Map<String, dynamic>>((ref) {
  return SettingsService();
});
