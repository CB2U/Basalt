import 'package:flutter_test/flutter_test.dart';
import 'package:basalt/src/features/editor/application/tab_manager.dart';

void main() {
  group('TabManager', () {
    late TabManager tabManager;

    setUp(() {
      tabManager = TabManager();
    });

    test('initial state is empty', () {
      expect(tabManager.state.tabs, isEmpty);
      expect(tabManager.state.activeIndex, -1);
    });

    test('openFile adds a tab and sets it active', () {
      tabManager.openFile('/path/to/file1.md', 'content1');
      expect(tabManager.state.tabs.length, 1);
      expect(tabManager.state.activeIndex, 0);
      expect(tabManager.state.tabs[0].path, '/path/to/file1.md');
    });

    test('openFile switches to existing tab if already open', () {
      tabManager.openFile('/path/to/file1.md', 'content1');
      tabManager.openFile('/path/to/file2.md', 'content2');
      
      expect(tabManager.state.activeIndex, 1);
      
      tabManager.openFile('/path/to/file1.md', 'content1');
      expect(tabManager.state.activeIndex, 0);
      expect(tabManager.state.tabs.length, 2);
    });

    test('limits tabs to 10 and removes LRU', () async {
      // Open 10 files
      for (int i = 0; i < 10; i++) {
        tabManager.openFile('/path/to/file$i.md', 'content$i');
        // Small delay to ensure lastAccessed time difference
        await Future.delayed(const Duration(milliseconds: 10));
      }
      
      expect(tabManager.state.tabs.length, 10);
      expect(tabManager.state.tabs[0].path, '/path/to/file0.md'); // Oldest
      
      // Access file0 to make it recent
      tabManager.openFile('/path/to/file0.md', 'content0');
      
      // Now file1 is the LRU (index 1 originally, now index 0 in the list effectively if we didn't reorder? 
      // Wait, my implementation preserves order but updates lastAccessed.
      // So file1 should be the one with oldest lastAccessed.
      
      // Open 11th file
      tabManager.openFile('/path/to/file11.md', 'content11');
      
      expect(tabManager.state.tabs.length, 10);
      // file1 should be gone
      expect(tabManager.state.tabs.any((t) => t.path == '/path/to/file1.md'), isFalse);
      // file0 should be present
      expect(tabManager.state.tabs.any((t) => t.path == '/path/to/file0.md'), isTrue);
    });

    test('closeTab removes tab and updates active index', () {
      tabManager.openFile('/path/to/file1.md', 'content1');
      tabManager.openFile('/path/to/file2.md', 'content2');
      tabManager.openFile('/path/to/file3.md', 'content3');
      
      // Active is file3 (index 2)
      
      // Close file2 (index 1)
      tabManager.closeTab('/path/to/file2.md');
      
      expect(tabManager.state.tabs.length, 2);
      expect(tabManager.state.activeIndex, 1); // Should still point to file3 (now index 1)
      expect(tabManager.state.tabs[1].path, '/path/to/file3.md');
      
      // Close active tab (file3)
      tabManager.closeTab('/path/to/file3.md');
      expect(tabManager.state.tabs.length, 1);
      expect(tabManager.state.activeIndex, 0); // Should point to file1
    });
  });
}
