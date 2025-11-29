import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:basalt/src/features/editor/presentation/editor_screen.dart';
import 'package:basalt/src/shared/theme/app_theme.dart';

void main() {
  testWidgets('Editor widget test', (WidgetTester tester) async {
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(
        theme: AppTheme.oledDarkTheme,
        home: const EditorScreen(
          filePath: '/tmp/test.md',
          initialContent: '',
          vaultPath: '/tmp',
        ),
      ),
    ));

    // Verify TextField is present
    expect(find.byType(TextField), findsOneWidget);
    
    // Type [[ to trigger overlay (conceptually)
    await tester.enterText(find.byType(TextField), '[[');
    await tester.pump();

    // In a real implementation, we would check for the overlay here.
    // Since we haven't implemented the overlay yet, we just verify the text input.
    expect(find.text('[['), findsOneWidget);
  });
}
