import 'package:flutter_test/flutter_test.dart';
import 'package:basalt/src/features/vault/domain/note_model.dart';

void main() {
  group('Note Model Tests', () {
    test('should create Note from content correctly', () {
      final path = '/tmp/test.md';
      final content = '# Hello World\nThis is a test note.';
      final lastModified = DateTime.now();

      final note = Note.fromContent(path, content, lastModified);

      expect(note.path, path);
      expect(note.content, content);
      expect(note.lastModified, lastModified);
      expect(note.links, isEmpty);
    });

    test('should parse wiki links correctly', () {
      final path = '/tmp/links.md';
      final content = 'This is a link to [[Another Note]] and [[Yet Another]].';
      final lastModified = DateTime.now();

      final note = Note.fromContent(path, content, lastModified);

      expect(note.links, containsAll(['Another Note', 'Yet Another']));
      expect(note.links.length, 2);
    });

    test('should handle empty links', () {
      final path = '/tmp/empty_links.md';
      final content = 'This is an empty link [[]].';
      final lastModified = DateTime.now();

      final note = Note.fromContent(path, content, lastModified);

      expect(note.links, contains(''));
    });
    
    test('should ignore malformed links', () {
       final path = '/tmp/malformed.md';
       final content = 'This is not a link [[Unclosed';
       final lastModified = DateTime.now();
       
       final note = Note.fromContent(path, content, lastModified);
       
       expect(note.links, isEmpty);
    });
  });
}
