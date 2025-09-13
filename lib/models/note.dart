// lib/models/note.dart
class Note {
  String id;
  String title;
  String content;
  DateTime lastEdited;
  String? userId; // nullable for dummy data

  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.lastEdited,
    this.userId,
  });

  // 👇 Factory to build from API JSON
  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      lastEdited: DateTime.parse(json['updated_at']),
      userId: json['user_id'],
    );
  }

  // 👇 Convert to JSON for API requests
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'content': content,
    };
  }
}
