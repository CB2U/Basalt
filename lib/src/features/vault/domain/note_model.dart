import 'package:equatable/equatable.dart';

class Note extends Equatable {
  final String path;
  final String content;
  final DateTime lastModified;
  final List<String> links;

  const Note({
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

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      path: json['path'],
      content: json['content'],
      lastModified: DateTime.parse(json['lastModified']),
      links: List<String>.from(json['links']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'path': path,
      'content': content,
      'lastModified': lastModified.toIso8601String(),
      'links': links,
    };
  }

  static List<String> _parseLinks(String content) {
    final regex = RegExp(r'\[\[(.*?)\]\]');
    final matches = regex.allMatches(content);
    return matches.map((m) => m.group(1)!).toList();
  }

  @override
  List<Object?> get props => [path, content, lastModified, links];
}
