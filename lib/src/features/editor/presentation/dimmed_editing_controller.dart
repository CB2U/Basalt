import 'package:flutter/material.dart';
import '../../../shared/theme/app_theme.dart';

class DimmedEditingController extends TextEditingController {
  DimmedEditingController({super.text});

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final List<TextSpan> children = [];
    final String text = this.text;
    
    // Regex for markdown syntax: headers (#), bold (**), links ([[]])
    // Capturing groups: 1: syntax, 2: content, 3: syntax (for paired)
    // Simplified regex for demonstration, can be expanded
    final RegExp regex = RegExp(r'(#+)|(\*\*)|(\[\[)|(\]\])');

    int currentIndex = 0;
    
    for (final Match match in regex.allMatches(text)) {
      // Add text before match
      if (match.start > currentIndex) {
        children.add(TextSpan(
          text: text.substring(currentIndex, match.start),
          style: style?.copyWith(color: AppTheme.oledDarkTheme.colorScheme.primary),
        ));
      }

      // Add matched syntax in dimmed color
      children.add(TextSpan(
        text: match.group(0),
        style: style?.copyWith(color: AppTheme.oledDarkTheme.colorScheme.secondary),
      ));

      currentIndex = match.end;
    }

    // Add remaining text
    if (currentIndex < text.length) {
      children.add(TextSpan(
        text: text.substring(currentIndex),
        style: style?.copyWith(color: AppTheme.oledDarkTheme.colorScheme.primary),
      ));
    }

    return TextSpan(style: style, children: children);
  }
}
