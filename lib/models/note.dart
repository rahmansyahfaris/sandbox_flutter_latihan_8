import 'package:hive/hive.dart';

part 'note.g.dart';

@HiveType(typeId: 1)
class Note extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String content;

  @HiveField(3)
  DateTime lastEdited;

  @HiveField(4)
  String? userId; // nullable for dummy data

  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.lastEdited,
    this.userId,
  });
}
