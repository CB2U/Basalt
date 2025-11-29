import 'package:flutter_test/flutter_test.dart';
import 'package:basalt/src/features/editor/application/tab_manager.dart';

void main() {
  group('TabManager', () {
    late TabManager tabManager;
    late DateTime currentTime;

    setUp(() {
      currentTime = DateTime(2024, 1, 1, 12, 0, 0);
      tabManager = TabManager(
        now: () {
          currentTime = currentTime.add(const Duration(milliseconds: 1));
          return currentTime;
        },
      );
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

    test('limits tabs to 10 and removes the oldest before adding a new one', () {
      for (int i = 0; i < 11; i++) {
        tabManager.openFile('/path/to/file$i.md', 'content$i');
      }

      expect(tabManager.state.tabs.length, 10);
      expect(tabManager.state.tabs.any((t) => t.path == '/path/to/file0.md'), isFalse);
      expect(tabManager.state.tabs.any((t) => t.path == '/path/to/file10.md'), isTrue);
    });

    test('updateMaxTabs trims open tabs when limit decreases', () {
      for (int i = 0; i < 5; i++) {
        tabManager.openFile('/path/to/file$i.md', 'content$i');
      }
      tabManager.updateMaxTabs(3);

      expect(tabManager.state.tabs.length, 3);
      expect(tabManager.state.tabs.any((t) => t.path == '/path/to/file0.md'), isFalse);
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
