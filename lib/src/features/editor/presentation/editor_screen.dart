import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../settings/data/settings_service.dart';
import 'dimmed_editing_controller.dart';
import 'editor_toolbar.dart';
import 'markdown_preview.dart';
import '../../vault/data/storage_service.dart';

class EditorScreen extends ConsumerStatefulWidget {
  final String filePath;
  final String initialContent;
  final String vaultPath;

  const EditorScreen({
    super.key,
    required this.filePath,
    required this.initialContent,
    required this.vaultPath,
  });

  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen> {
  late DimmedEditingController _controller;
  bool _isEditing = true;
  Timer? _autoSaveTimer;
  DateTime? _lastSavedTime;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = DimmedEditingController();
    _controller.text = widget.initialContent;
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _autoSaveTimer?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    _autoSaveTimer?.cancel();
    final settings = ref.read(settingsServiceProvider);
    final interval = settings['autoSaveInterval'] as int? ?? 30;
    _autoSaveTimer = Timer(Duration(seconds: interval), _saveNote);
  }

  Future<void> _saveNote() async {
    final storage = ref.read(storageServiceProvider);
    await storage.saveNote(widget.filePath, _controller.text);
    if (mounted) {
      setState(() {
        _lastSavedTime = DateTime.now();
      });
    }
  }

  void _handleTabKey() {
    final settings = ref.read(settingsServiceProvider);
    final tabSize = settings['tabSize'] as int? ?? 2;
    final spaces = ' ' * tabSize;
    
    final text = _controller.text;
    final selection = _controller.selection;
    
    if (selection.isValid) {
      final newText = text.replaceRange(selection.start, selection.end, spaces);
      _controller.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: selection.start + spaces.length),
      );
    }
  }

  bool _showPreview = true;

  @override
  Widget build(BuildContext context) {
    final isDesktop = Platform.isLinux || Platform.isWindows || Platform.isMacOS;

    return Scaffold(
      appBar: AppBar(
        title: Text(isDesktop ? 'Edit & Preview' : (_isEditing ? 'Edit' : 'Preview')),
        actions: [
          if (isDesktop)
            IconButton(
              icon: Icon(_showPreview ? Icons.vertical_split : Icons.crop_square),
              tooltip: _showPreview ? 'Hide Preview' : 'Show Split View',
              onPressed: () {
                setState(() {
                  _showPreview = !_showPreview;
                });
              },
            ),
          if (!isDesktop)
            IconButton(
              icon: Icon(_isEditing ? Icons.visibility : Icons.edit),
              onPressed: () {
                setState(() {
                  _isEditing = !_isEditing;
                });
              },
            ),
        ],
      ),
      body: Column(
        children: [
          if (_isEditing || isDesktop) EditorToolbar(controller: _controller),
          Expanded(
            child: isDesktop
                ? (_showPreview
                    ? Row(
                        children: [
                          Expanded(child: _buildEditor()),
                          const VerticalDivider(width: 1),
                          Expanded(
                            child: MarkdownPreview(
                              content: _controller.text,
                              vaultPath: widget.vaultPath,
                            ),
                          ),
                        ],
                      )
                    : _buildEditor())
                : (_isEditing
                    ? _buildEditor()
                    : MarkdownPreview(
                        content: _controller.text,
                        vaultPath: widget.vaultPath,
                      )),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        color: Theme.of(context).colorScheme.surface,
        child: Text(
          _lastSavedTime != null
              ? 'Last saved: ${DateFormat.Hms().format(_lastSavedTime!)}'
              : 'Unsaved changes',
          style: Theme.of(context).textTheme.bodySmall,
          textAlign: TextAlign.end,
        ),
      ),
    );
  }

  Widget _buildEditor() {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.tab): _handleTabKey,
        const SingleActivator(LogicalKeyboardKey.bracketLeft): () => _handleAutoPair('[', ']'),
        const SingleActivator(LogicalKeyboardKey.bracketLeft, shift: true): () => _handleAutoPair('{', '}'),
        const SingleActivator(LogicalKeyboardKey.digit9, shift: true): () => _handleAutoPair('(', ')'),
      },
      child: TextField(
        controller: _controller,
        focusNode: _focusNode,
        maxLines: null,
        expands: true,
        style: Theme.of(context).textTheme.bodyMedium,
        decoration: const InputDecoration(
          border: InputBorder.none,
          contentPadding: EdgeInsets.all(16),
        ),
        contextMenuBuilder: (context, editableTextState) {
          return AdaptiveTextSelectionToolbar(
            anchors: editableTextState.contextMenuAnchors,
            children: [
              // Standard options
              ...editableTextState.contextMenuButtonItems.map((item) {
                return ContextMenuButtonItem(
                  onPressed: item.onPressed,
                  label: item.label,
                  type: item.type,
                );
              }).map((item) => TextSelectionToolbarTextButton(
                padding: const EdgeInsets.all(8.0),
                onPressed: item.onPressed,
                child: Text(item.label ?? ''),
              )),
              
              // Custom formatting options
              TextSelectionToolbarTextButton(
                padding: const EdgeInsets.all(8.0),
                onPressed: () {
                  _applyFormatting('**', '**');
                  editableTextState.hideToolbar();
                },
                child: const Text('Bold'),
              ),
              TextSelectionToolbarTextButton(
                padding: const EdgeInsets.all(8.0),
                onPressed: () {
                  _applyFormatting('*', '*');
                  editableTextState.hideToolbar();
                },
                child: const Text('Italic'),
              ),
              TextSelectionToolbarTextButton(
                padding: const EdgeInsets.all(8.0),
                onPressed: () {
                  _applyFormatting('### ', '');
                  editableTextState.hideToolbar();
                },
                child: const Text('Header'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _applyFormatting(String prefix, String suffix) {
    final text = _controller.text;
    final selection = _controller.selection;
    if (!selection.isValid) return;

    final newText = text.replaceRange(
      selection.start,
      selection.end,
      '$prefix${text.substring(selection.start, selection.end)}$suffix',
    );

    _controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection(
        baseOffset: selection.start + prefix.length,
        extentOffset: selection.end + prefix.length,
      ),
    );
    
    // Close context menu? It closes automatically on selection change usually.
  }

  void _handleAutoPair(String open, String close) {
    final text = _controller.text;
    final selection = _controller.selection;
    
    if (selection.isValid) {
      // Check if we are typing the second bracket of [[
      if (open == '[' && selection.start > 0 && text[selection.start - 1] == '[') {
        // We just typed [, and now we are typing another [.
        // The previous [ likely already triggered auto-pair, so we have [|]
        // If we type another [, we want [[|]]
        
        // Actually, the simplest way is to just insert the pair and move cursor.
        // If we select text, wrap it.
        
        if (selection.isCollapsed) {
          final newText = text.replaceRange(selection.start, selection.end, '$open$close');
          _controller.value = TextEditingValue(
            text: newText,
            selection: TextSelection.collapsed(offset: selection.start + 1),
          );
        } else {
          final newText = text.replaceRange(
            selection.start,
            selection.end,
            '$open${text.substring(selection.start, selection.end)}$close',
          );
          _controller.value = TextEditingValue(
            text: newText,
            selection: TextSelection(
              baseOffset: selection.start + 1,
              extentOffset: selection.end + 1,
            ),
          );
        }
      } else {
        // Standard auto-pair
        if (selection.isCollapsed) {
          final newText = text.replaceRange(selection.start, selection.end, '$open$close');
          _controller.value = TextEditingValue(
            text: newText,
            selection: TextSelection.collapsed(offset: selection.start + 1),
          );
        } else {
          final newText = text.replaceRange(
            selection.start,
            selection.end,
            '$open${text.substring(selection.start, selection.end)}$close',
          );
          _controller.value = TextEditingValue(
            text: newText,
            selection: TextSelection(
              baseOffset: selection.start + 1,
              extentOffset: selection.end + 1,
            ),
          );
        }
      }
    }
  }
}
