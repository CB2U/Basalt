import 'package:flutter/material.dart';

class EditorToolbar extends StatelessWidget {
  final TextEditingController controller;

  const EditorToolbar({super.key, required this.controller});

  void _insertText(String prefix, [String suffix = '']) {
    final text = controller.text;
    final selection = controller.selection;
    
    if (selection.start < 0) return;

    final newText = text.replaceRange(
      selection.start,
      selection.end,
      '$prefix${text.substring(selection.start, selection.end)}$suffix',
    );

    controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection(
        baseOffset: selection.start + prefix.length,
        extentOffset: selection.end + prefix.length,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.surface,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.format_bold),
            onPressed: () => _insertText('**', '**'),
            tooltip: 'Bold',
          ),
          IconButton(
            icon: const Icon(Icons.format_italic),
            onPressed: () => _insertText('*', '*'),
            tooltip: 'Italic',
          ),
          IconButton(
            icon: const Icon(Icons.title),
            onPressed: () => _insertText('# '),
            tooltip: 'Header',
          ),
          IconButton(
            icon: const Icon(Icons.check_box_outlined),
            onPressed: () => _insertText('- [ ] ', ''),
            tooltip: 'Checkbox',
          ),
          IconButton(
            icon: const Icon(Icons.format_strikethrough),
            onPressed: () => _insertText('~~', '~~'),
            tooltip: 'Strikethrough',
          ),
          IconButton(
            icon: const Icon(Icons.code),
            onPressed: () => _insertText('```\n', '\n```'),
            tooltip: 'Code Block',
          ),
          IconButton(
            icon: const Icon(Icons.format_quote),
            onPressed: () => _insertText('> ', ''),
            tooltip: 'Quote',
          ),
          IconButton(
            icon: const Icon(Icons.link),
            onPressed: () => _insertText('[', '](url)'),
            tooltip: 'Link',
          ),
          IconButton(
            icon: const Icon(Icons.list),
            onPressed: () => _insertText('- '),
            tooltip: 'List',
          ),
        ],
      ),
    );
  }
}
