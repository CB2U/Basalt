import 'package:flutter_riverpod/flutter_riverpod.dart';

enum PreviewLayout {
  editorOnly,
  split,
  previewOnly,
}

final previewLayoutProvider = StateProvider<PreviewLayout>((ref) {
  return PreviewLayout.split;
});
