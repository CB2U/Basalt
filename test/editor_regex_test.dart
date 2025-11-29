import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:basalt/src/features/editor/presentation/dimmed_editing_controller.dart';
import 'package:basalt/src/shared/theme/app_theme.dart';

void main() {
  testWidgets('DimmedEditingController regex test', (WidgetTester tester) async {
    // We need a context for Theme, so we pump a widget
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.oledDarkTheme,
      home: Builder(
        builder: (context) {
          final controller = DimmedEditingController();
          controller.text = 'Hello **World**';
          
          final span = controller.buildTextSpan(
            context: context,
            style: const TextStyle(color: Colors.white),
            withComposing: false,
          );

          // Expected structure:
          // "Hello " (primary)
          // "**" (secondary)
          // "World" (primary)
          // "**" (secondary)
          
          final children = span.children!;
          expect(children.length, 4);
          
          expect((children[0] as TextSpan).text, 'Hello ');
          expect((children[0] as TextSpan).style!.color, AppTheme.oledDarkTheme.colorScheme.primary);
          
          expect((children[1] as TextSpan).text, '**');
          expect((children[1] as TextSpan).style!.color, AppTheme.oledDarkTheme.colorScheme.secondary);
          
          expect((children[2] as TextSpan).text, 'World');
          expect((children[2] as TextSpan).style!.color, AppTheme.oledDarkTheme.colorScheme.primary);
          
          expect((children[3] as TextSpan).text, '**');
          expect((children[3] as TextSpan).style!.color, AppTheme.oledDarkTheme.colorScheme.secondary);

          return Container();
        },
      ),
    ));
  });
}
