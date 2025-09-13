// lib/models/user.dart
import 'package:hive/hive.dart';

part 'user.g.dart';

@HiveType(typeId: 0)
class User extends HiveObject {
  @HiveField(0)
  String id; // UUID

  @HiveField(1)
  String fullName; // added fullName

  @HiveField(2)
  String email;

  @HiveField(3)
  String password;

  User({
    required this.id,
    required this.fullName,
    required this.email,
    required this.password,
  });
}
