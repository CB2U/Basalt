import 'package:basalt/src/features/settings/data/settings_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EditorTab {
  final String path;
  final String content;
  final double scrollOffset;
  final TextSelection? selection;
  final DateTime lastAccessed;

  const EditorTab({
    required this.path,
    required this.content,
    this.scrollOffset = 0,
    this.selection,
    required this.lastAccessed,
  });

  EditorTab copyWith({
    String? content,
    double? scrollOffset,
    TextSelection? selection,
    DateTime? lastAccessed,
  }) {
    return EditorTab(
      path: path,
      content: content ?? this.content,
      scrollOffset: scrollOffset ?? this.scrollOffset,
      selection: selection ?? this.selection,
      lastAccessed: lastAccessed ?? this.lastAccessed,
    );
  }
}

class TabManagerState {
  final List<EditorTab> tabs;
  final int activeIndex;

  const TabManagerState({required this.tabs, required this.activeIndex});

  EditorTab? get activeTab => activeIndex >= 0 && activeIndex < tabs.length ? tabs[activeIndex] : null;
}

class TabManager extends StateNotifier<TabManagerState> {
  TabManager({int maxTabs = 10, DateTime Function()? now})
      : _maxTabs = maxTabs,
        _now = now ?? DateTime.now,
        super(const TabManagerState(tabs: [], activeIndex: -1));

  int _maxTabs;
  final DateTime Function() _now;

  int get maxTabs => _maxTabs;

  void openFile(String path, String initialContent) {
    final now = _now();
    final existingIndex = state.tabs.indexWhere((t) => t.path == path);
    if (existingIndex != -1) {
      final updatedTabs = [...state.tabs];
      updatedTabs[existingIndex] = updatedTabs[existingIndex].copyWith(lastAccessed: now);
      state = TabManagerState(tabs: updatedTabs, activeIndex: existingIndex);
      return;
    }

    var newTabs = [...state.tabs];
    var activeIndex = state.activeIndex;

    if (newTabs.length >= _maxTabs) {
      final lruIndex = _findLeastRecentlyUsedIndex(newTabs);
      newTabs.removeAt(lruIndex);
      if (activeIndex > lruIndex) {
        activeIndex -= 1;
      } else if (activeIndex == lruIndex) {
        activeIndex = newTabs.isEmpty ? -1 : newTabs.length - 1;
      }
    }

    final newTab = EditorTab(
      path: path,
      content: initialContent,
      lastAccessed: now,
    );

    state = TabManagerState(
      tabs: [...newTabs, newTab],
      activeIndex: newTabs.length,
    );
  }

  void closeTab(String path) {
    final index = state.tabs.indexWhere((t) => t.path == path);
    if (index == -1) return;

    final newTabs = [...state.tabs]..removeAt(index);
    var newActiveIndex = state.activeIndex;

    if (newTabs.isEmpty) {
      newActiveIndex = -1;
    } else if (state.activeIndex == index) {
      newActiveIndex = index >= newTabs.length ? newTabs.length - 1 : index;
    } else if (state.activeIndex > index) {
      newActiveIndex--;
    }

    state = TabManagerState(tabs: newTabs, activeIndex: newActiveIndex);
  }

  void closeActiveTab() {
    final activeTab = state.activeTab;
    if (activeTab != null) {
      closeTab(activeTab.path);
    }
  }

  void setActive(int index) {
    if (index >= 0 && index < state.tabs.length) {
      final updatedTabs = [...state.tabs];
      updatedTabs[index] = updatedTabs[index].copyWith(lastAccessed: _now());
      state = TabManagerState(tabs: updatedTabs, activeIndex: index);
    }
  }

  void updateTabState(
    String path, {
    String? content,
    double? scrollOffset,
    TextSelection? selection,
  }) {
    final index = state.tabs.indexWhere((t) => t.path == path);
    if (index != -1) {
      final updatedTabs = [...state.tabs];
      updatedTabs[index] = updatedTabs[index].copyWith(
        content: content,
        scrollOffset: scrollOffset,
        selection: selection,
        lastAccessed: _now(),
      );
      state = TabManagerState(tabs: updatedTabs, activeIndex: state.activeIndex);
    }
  }

  void updateMaxTabs(int newMax) {
    _maxTabs = newMax < 1 ? 1 : newMax;
    _enforceLimit();
  }

  void _enforceLimit() {
    var tabs = [...state.tabs];
    var activeIndex = state.activeIndex;
    while (tabs.length > _maxTabs) {
      final lruIndex = _findLeastRecentlyUsedIndex(tabs);
      tabs.removeAt(lruIndex);
      if (activeIndex > lruIndex) {
        activeIndex -= 1;
      } else if (activeIndex == lruIndex) {
        activeIndex = tabs.isEmpty ? -1 : tabs.length - 1;
      }
    }
    state = TabManagerState(tabs: tabs, activeIndex: activeIndex);
  }

  int _findLeastRecentlyUsedIndex(List<EditorTab> tabs) {
    var lruIndex = 0;
    for (var i = 1; i < tabs.length; i++) {
      if (tabs[i].lastAccessed.isBefore(tabs[lruIndex].lastAccessed)) {
        lruIndex = i;
      }
    }
    return lruIndex;
  }
}

final tabManagerProvider = StateNotifierProvider<TabManager, TabManagerState>((ref) {
  final settings = ref.read(settingsServiceProvider);
  final initialMax = settings['maxTabs'] as int? ?? 10;
  final manager = TabManager(maxTabs: initialMax);

  ref.listen<Map<String, dynamic>>(settingsServiceProvider, (previous, next) {
    final nextMax = next['maxTabs'] as int? ?? initialMax;
    if (nextMax != manager.maxTabs) {
      manager.updateMaxTabs(nextMax);
    }
  });

  return manager;
});
