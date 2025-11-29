import 'dart:io';

import 'package:basalt/src/features/editor/application/editor_view_state.dart';
import 'package:basalt/src/features/editor/application/tab_manager.dart';
import 'package:basalt/src/features/editor/presentation/dimmed_editing_controller.dart';
import 'package:basalt/src/features/editor/presentation/editor_toolbar.dart';
import 'package:basalt/src/features/editor/presentation/markdown_preview.dart';
import 'package:basalt/src/features/settings/data/settings_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EditorScreen extends ConsumerStatefulWidget {
  final EditorTab tab;
  final String vaultPath;

  const EditorScreen({
    super.key,
    required this.tab,
    required this.vaultPath,
  });

  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen> {
  late final DimmedEditingController _controller;
  late final ScrollController _scrollController;
  late final FocusNode _focusNode;
  String _lastText = '';
  bool _isHandlingAutoPair = false;
  bool _triedScrollRestore = false;

  @override
  void initState() {
    super.initState();
    _controller = DimmedEditingController(text: widget.tab.content);
    _scrollController = ScrollController();
    _focusNode = FocusNode();
    _lastText = widget.tab.content;

    _controller.addListener(_handleTextChanged);
    _scrollController.addListener(_handleScrollChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _restorePosition();
    });
  }

  @override
  void didUpdateWidget(EditorScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.tab.path != oldWidget.tab.path) {
      _controller.value = TextEditingValue(
        text: widget.tab.content,
        selection: widget.tab.selection ??
            TextSelection.collapsed(offset: widget.tab.content.length),
      );
      _lastText = widget.tab.content;
      _triedScrollRestore = false;
      _restorePosition();
      return;
    }

    if (widget.tab.content != _controller.text) {
      _controller.value = _controller.value.copyWith(
        text: widget.tab.content,
        selection: widget.tab.selection ??
            TextSelection.collapsed(offset: widget.tab.content.length),
      );
      _lastText = widget.tab.content;
    } else if (widget.tab.selection != null &&
        widget.tab.selection != _controller.selection) {
      _controller.selection = widget.tab.selection!;
    }

    if (widget.tab.scrollOffset != _scrollController.offset) {
      _restoreScroll();
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_handleTextChanged)
      ..dispose();
    _scrollController
      ..removeListener(_handleScrollChanged)
      ..dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _restorePosition() {
    final selection = widget.tab.selection ??
        TextSelection.collapsed(offset: _controller.text.length);
    _controller.selection = selection;
    _restoreScroll();
  }

  void _restoreScroll() {
    if (!_scrollController.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _restoreScroll());
      return;
    }
    final maxOffset = _scrollController.position.maxScrollExtent;
    if (widget.tab.scrollOffset > 0 && maxOffset == 0 && !_triedScrollRestore) {
      _triedScrollRestore = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _restoreScroll());
      return;
    }
    _triedScrollRestore = false;
    final target = widget.tab.scrollOffset.clamp(0, maxOffset) as double;
    _scrollController.jumpTo(target);
  }

  void _handleTextChanged() {
    if (_isHandlingAutoPair) {
      _updateTabState();
      _lastText = _controller.text;
      setState(() {});
      return;
    }

    _handleAutoPairing();
    _updateTabState();
    setState(() {});
    _lastText = _controller.text;
  }

  void _handleScrollChanged() {
    _updateTabState();
  }

  void _handleAutoPairing() {
    final selection = _controller.selection;
    final text = _controller.text;

    if (!selection.isValid || selection.baseOffset != selection.extentOffset) {
      return;
    }

    if (text.length <= _lastText.length) {
      return; // Only react to insertions
    }

    final cursor = selection.baseOffset;
    if (cursor >= 2) {
      final lastTwo = text.substring(cursor - 2, cursor);
      if (lastTwo == '[[') {
        final ahead = cursor + 2 <= text.length ? text.substring(cursor, cursor + 2) : '';
        if (ahead != ']]') {
          _insertAutoPair(']]');
        }
        return;
      }
    }

    if (cursor >= 1) {
      final lastChar = text.substring(cursor - 1, cursor);
      final pairings = {
        '(': ')',
        '{': '}',
        '"': '"',
        "'": "'",
      };
      final closing = pairings[lastChar];
      if (closing != null) {
        final aheadChar = cursor < text.length ? text.substring(cursor, cursor + 1) : '';
        if (aheadChar != closing) {
          _insertAutoPair(closing);
        }
      }
    }
  }

  void _insertAutoPair(String closing) {
    _isHandlingAutoPair = true;
    final selection = _controller.selection;
    final text = _controller.text;
    final newText = text.replaceRange(selection.start, selection.end, closing);
    // The cursor stays where the user left it; the closing pair appears after it.
    _controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: selection.start),
    );
    _isHandlingAutoPair = false;
  }

  void _updateTabState() {
    ref.read(tabManagerProvider.notifier).updateTabState(
          widget.tab.path,
          content: _controller.text,
          scrollOffset: _scrollController.hasClients ? _scrollController.offset : widget.tab.scrollOffset,
          selection: _controller.selection,
        );
  }

  void _insertTabSpaces(int tabSize) {
    final selection = _controller.selection;
    if (!selection.isValid) return;

    final spaces = ' ' * tabSize;
    final newText = _controller.text.replaceRange(selection.start, selection.end, spaces);
    final newOffset = selection.start + spaces.length;
    _controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newOffset),
    );
  }

  void _wrapSelection(String prefix, String suffix) {
    final selection = _controller.selection;
    if (!selection.isValid) return;

    final text = _controller.text;
    final selectedText = text.substring(selection.start, selection.end);
    final newText = text.replaceRange(selection.start, selection.end, '$prefix$selectedText$suffix');
    final newSelection = TextSelection(
      baseOffset: selection.start + prefix.length,
      extentOffset: selection.end + prefix.length,
    );
    _controller.value = TextEditingValue(text: newText, selection: newSelection);
  }

  @override
  Widget build(BuildContext context) {
    final layout = ref.watch(previewLayoutProvider);
    final settings = ref.watch(settingsServiceProvider);
    final tabSize = settings['tabSize'] as int? ?? 2;
    final isMobile = !kIsWeb && (Platform.isAndroid || Platform.isIOS);
    if (isMobile && layout == PreviewLayout.split) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(previewLayoutProvider.notifier).state = PreviewLayout.editorOnly;
      });
    }
    final effectiveLayout = isMobile && layout == PreviewLayout.split ? PreviewLayout.editorOnly : layout;

    return Column(
      children: [
        _buildToolbar(context, effectiveLayout, tabSize, isMobile),
        Expanded(
          child: isMobile
              ? _buildMobileView(effectiveLayout, tabSize)
              : _buildDesktopView(effectiveLayout, tabSize),
        ),
      ],
    );
  }

  Widget _buildToolbar(
    BuildContext context,
    PreviewLayout layout,
    int tabSize,
    bool isMobile,
  ) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      color: Theme.of(context).colorScheme.surface,
      child: Row(
        children: [
          EditorToolbar(controller: _controller),
          const Spacer(),
          if (isMobile)
            SegmentedButton<PreviewLayout>(
              segments: const [
                ButtonSegment(value: PreviewLayout.editorOnly, label: Text('Edit')),
                ButtonSegment(value: PreviewLayout.previewOnly, label: Text('Read')),
              ],
              selected: {layout == PreviewLayout.previewOnly ? PreviewLayout.previewOnly : PreviewLayout.editorOnly},
              onSelectionChanged: (selection) {
                ref.read(previewLayoutProvider.notifier).state = selection.first;
              },
            )
          else
            IconButton(
              tooltip: layout == PreviewLayout.split ? 'Hide Preview' : 'Show Preview',
              icon: Icon(layout == PreviewLayout.split ? Icons.close_fullscreen : Icons.vertical_split),
              onPressed: () => _togglePreview(isMobile, layout),
            ),
          IconButton(
            tooltip: 'Refocus editor',
            icon: const Icon(Icons.edit),
            onPressed: () => _focusNode.requestFocus(),
          ),
          Text(
            'Spaces: $tabSize',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopView(PreviewLayout layout, int tabSize) {
    final showPreview = layout == PreviewLayout.split;

    return Row(
      children: [
        Expanded(
          child: _buildEditorSurface(tabSize),
        ),
        if (showPreview) ...[
          VerticalDivider(
            width: 1,
            color: Theme.of(context).dividerColor,
          ),
          Expanded(
            child: Container(
              color: Theme.of(context).colorScheme.surface,
              padding: const EdgeInsets.all(12),
              child: MarkdownPreview(
                content: _controller.text,
                vaultPath: widget.vaultPath,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildMobileView(PreviewLayout layout, int tabSize) {
    final showPreviewOnly = layout == PreviewLayout.previewOnly;
    if (showPreviewOnly) {
      return Container(
        color: Theme.of(context).colorScheme.surface,
        padding: const EdgeInsets.all(12),
        child: MarkdownPreview(
          content: _controller.text,
          vaultPath: widget.vaultPath,
        ),
      );
    }

    return _buildEditorSurface(tabSize);
  }

  Widget _buildEditorSurface(int tabSize) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.background,
      ),
      child: Focus(
        focusNode: _focusNode,
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.tab) {
            _insertTabSpaces(tabSize);
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: _controller,
            scrollController: _scrollController,
            autofocus: true,
            maxLines: null,
            expands: true,
            keyboardType: TextInputType.multiline,
            textAlignVertical: TextAlignVertical.top,
            decoration: const InputDecoration(
              border: InputBorder.none,
              hintText: 'Start writing...',
            ),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontFamily: 'JetBrains Mono',
                  height: 1.4,
                ),
            contextMenuBuilder: (context, editableTextState) => _buildContextMenu(editableTextState),
          ),
        ),
      ),
    );
  }

  Widget _buildContextMenu(EditableTextState editableTextState) {
    return AdaptiveTextSelectionToolbar.buttonItems(
      anchors: editableTextState.contextMenuAnchors,
      buttonItems: [
        ContextMenuButtonItem(
          onPressed: () => editableTextState.cutSelection(SelectionChangedCause.longPress),
          label: 'Cut',
        ),
        ContextMenuButtonItem(
          onPressed: () => editableTextState.copySelection(SelectionChangedCause.longPress),
          label: 'Copy',
        ),
        ContextMenuButtonItem(
          onPressed: () => editableTextState.pasteText(SelectionChangedCause.longPress),
          label: 'Paste',
        ),
        ContextMenuButtonItem(
          onPressed: () => _wrapSelection('**', '**'),
          label: 'Bold',
        ),
        ContextMenuButtonItem(
          onPressed: () => _wrapSelection('*', '*'),
          label: 'Italic',
        ),
        ContextMenuButtonItem(
          onPressed: () => _wrapSelection('# ', ''),
          label: 'Make Header',
        ),
      ],
    );
  }

  void _togglePreview(bool isMobile, PreviewLayout layout) {
    final notifier = ref.read(previewLayoutProvider.notifier);
    if (isMobile) {
      notifier.state =
          layout == PreviewLayout.previewOnly ? PreviewLayout.editorOnly : PreviewLayout.previewOnly;
    } else {
      notifier.state = layout == PreviewLayout.split ? PreviewLayout.editorOnly : PreviewLayout.split;
    }
  }
}
