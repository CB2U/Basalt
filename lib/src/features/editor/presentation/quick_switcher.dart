import 'package:basalt/src/features/editor/application/tab_manager.dart';
import 'package:basalt/src/features/vault/application/vault_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

class QuickSwitcher extends ConsumerStatefulWidget {
  const QuickSwitcher({super.key});

  @override
  ConsumerState<QuickSwitcher> createState() => _QuickSwitcherState();
}

class _QuickSwitcherState extends ConsumerState<QuickSwitcher> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int _fuzzyScore(String query, String value) {
    if (query.isEmpty) return 0;
    var score = 0;
    var lastIndex = -1;

    for (final char in query.split('')) {
      final index = value.indexOf(char, lastIndex + 1);
      if (index == -1) {
        return -1;
      }
      final proximity = index - lastIndex;
      score += (proximity <= 1) ? 3 : 1;
      lastIndex = index;
    }
    return score;
  }

  @override
  Widget build(BuildContext context) {
    final notesAsync = ref.watch(vaultNotesProvider);

    return Dialog(
      child: Container(
        width: 500,
        height: 400,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Type to search...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  _query = value.toLowerCase();
                });
              },
            ),
            const SizedBox(height: 16),
            Expanded(
              child: notesAsync.when(
                data: (notes) {
                  final matches = notes.map((note) {
                    final score = _fuzzyScore(_query, p.basename(note.path).toLowerCase());
                    return (note: note, score: score);
                  }).where((entry) => entry.score >= 0).toList()
                    ..sort((a, b) => b.score.compareTo(a.score));

                  return ListView.builder(
                    itemCount: matches.length,
                    itemBuilder: (context, index) {
                      final note = matches[index].note;
                      return ListTile(
                        title: Text(p.basename(note.path)),
                        subtitle: Text(note.path),
                        onTap: () {
                          Navigator.pop(context);
                          ref.read(tabManagerProvider.notifier).openFile(note.path, note.content);
                        },
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, stack) => Center(child: Text('Error: $err')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
