class Note {
  final String path;
  final String content;
  final DateTime lastModified;
  final List<String> links;

  Note({
    required this.path,
    required this.content,
    required this.lastModified,
    required this.links,
  });

  factory Note.fromContent(String path, String content, DateTime lastModified) {
    return Note(
      path: path,
      content: content,
      lastModified: lastModified,
      links: _parseLinks(content),
    );
  }

  static List<String> _parseLinks(String content) {
    final regex = RegExp(r'\[\[(.*?)\]\]');
    final matches = regex.allMatches(content);
    return matches.map((m) => m.group(1)!).toList();
  }
}
