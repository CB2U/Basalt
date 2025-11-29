import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EditorTab {
  final String path;
  final String content;
  final double scrollOffset;
  final TextSelection? selection;
  final DateTime lastAccessed;

  EditorTab({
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

  TabManagerState({required this.tabs, required this.activeIndex});

  EditorTab? get activeTab => activeIndex >= 0 && activeIndex < tabs.length ? tabs[activeIndex] : null;
}

class TabManager extends StateNotifier<TabManagerState> {
  TabManager() : super(TabManagerState(tabs: [], activeIndex: -1));

  void openFile(String path, String initialContent) {
    final existingIndex = state.tabs.indexWhere((t) => t.path == path);
    if (existingIndex != -1) {
      // Switch to existing
      state = TabManagerState(
        tabs: [
          ...state.tabs.sublist(0, existingIndex),
          state.tabs[existingIndex].copyWith(lastAccessed: DateTime.now()),
          ...state.tabs.sublist(existingIndex + 1),
        ],
        activeIndex: existingIndex,
      );
      return;
    }

    // Add new
    var newTabs = [...state.tabs];
    if (newTabs.length >= 10) {
      // Remove LRU (oldest lastAccessed)
      newTabs.sort((a, b) => a.lastAccessed.compareTo(b.lastAccessed));
      newTabs.removeAt(0); // Remove oldest
      // Re-sort by original order? No, the order in the tab bar usually matters. 
      // This logic is slightly flawed for a tab bar where position matters.
      // Let's just remove the one that was accessed longest ago, but keep the visual order?
      // For simplicity, let's just remove the first one if we assume they are ordered by opening time?
      // Actually, standard behavior is usually just closing the oldest one.
      // Let's stick to a simple LRU removal but keep the list order for the UI.
      
      // Re-implementation: Find index of LRU
      int lruIndex = 0;
      for (int i = 1; i < state.tabs.length; i++) {
        if (state.tabs[i].lastAccessed.isBefore(state.tabs[lruIndex].lastAccessed)) {
          lruIndex = i;
        }
      }
      newTabs = [...state.tabs]; // Reset to original order
      newTabs.removeAt(lruIndex);
    }

    final newTab = EditorTab(
      path: path,
      content: initialContent,
      lastAccessed: DateTime.now(),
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
    int newActiveIndex = state.activeIndex;

    if (newTabs.isEmpty) {
      newActiveIndex = -1;
    } else if (state.activeIndex == index) {
      // Closed active tab, switch to nearest
      newActiveIndex = index >= newTabs.length ? newTabs.length - 1 : index;
    } else if (state.activeIndex > index) {
      // Closed tab before active, shift index
      newActiveIndex--;
    }

    state = TabManagerState(tabs: newTabs, activeIndex: newActiveIndex);
  }

  void setActive(int index) {
    if (index >= 0 && index < state.tabs.length) {
      final updatedTabs = [...state.tabs];
      updatedTabs[index] = updatedTabs[index].copyWith(lastAccessed: DateTime.now());
      state = TabManagerState(tabs: updatedTabs, activeIndex: index);
    }
  }

  void updateTabState(String path, {String? content, double? scrollOffset, TextSelection? selection}) {
    final index = state.tabs.indexWhere((t) => t.path == path);
    if (index != -1) {
      final updatedTabs = [...state.tabs];
      updatedTabs[index] = updatedTabs[index].copyWith(
        content: content,
        scrollOffset: scrollOffset,
        selection: selection,
        lastAccessed: DateTime.now(),
      );
      state = TabManagerState(tabs: updatedTabs, activeIndex: state.activeIndex);
    }
  }
}

final tabManagerProvider = StateNotifierProvider<TabManager, TabManagerState>((ref) {
  return TabManager();
});
