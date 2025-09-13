// lib/providers/notes_provider.dart
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/note.dart';
import '../services/auth_service.dart';
import '../constants.dart'; // for baseUrl

class NotesProvider extends ChangeNotifier {
  List<Note> _notes = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Note> get notes => _notes;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchNotesFromApi() async {
    final token = await AuthService.getToken();
    debugPrint("Fetching notes, token: $token");
    if (token == null) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/notes'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      debugPrint(
        "Fetch notes response: ${response.statusCode} ${response.body}",
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final List<dynamic> data = body['data'];

        _notes =
            data.map((noteJson) {
              final note = Note(
                id: noteJson['id'],
                title: noteJson['title'],
                content: noteJson['content'],
                lastEdited: DateTime.parse(noteJson['updated_at']),
                userId: noteJson['user_id'],
              );
              debugPrint("Loaded note: ${note.id}, userId: ${note.userId}");
              return note;
            }).toList();
      } else {
        _errorMessage = "Failed to load notes (${response.statusCode})";
      }
    } catch (e) {
      _errorMessage = "An error occurred: $e";
    } finally {
      _isLoading = false;
      notifyListeners();
      debugPrint("Finished fetching notes. Total notes: ${_notes.length}");
    }
  }

  Future<void> addNote(Note newNote) async {
    final token = await AuthService.getToken();
    debugPrint("Adding note: ${newNote.title}, token: $token");
    if (token == null) return;

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/notes'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(newNote.toJson()),
      );

      debugPrint("Add note response: ${response.statusCode} ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = jsonDecode(response.body);
        final note = Note.fromJson(body['data']);
        debugPrint("Note created: ${note.id}, userId: ${note.userId}");
        _notes.add(note);
        notifyListeners();
        debugPrint("Notes after adding: ${_notes.map((n) => n.id).toList()}");
      } else {
        debugPrint("Failed to add note: ${response.body}");
      }
    } catch (e) {
      debugPrint("Error adding note: $e");
    }
  }

  Future<void> updateNote(Note note) async {
    debugPrint("Updating note: ${note.id}");
    final token = await AuthService.getToken();
    if (token == null) return;

    try {
      final response = await http.put(
        Uri.parse('$baseUrl/notes/${note.id}'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'title': note.title, 'content': note.content}),
      );

      debugPrint(
        "Update note response: ${response.statusCode} ${response.body}",
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final updated = body['data'];

        final index = _notes.indexWhere((n) => n.id == note.id);
        if (index != -1) {
          _notes[index] = Note(
            id: updated['id'],
            title: updated['title'],
            content: updated['content'],
            lastEdited: DateTime.parse(updated['updated_at']),
            userId: updated['user_id'],
          );
          notifyListeners();
          debugPrint("Note updated locally: ${_notes[index].id}");
        }
      } else {
        debugPrint("Failed to update note: ${response.body}");
      }
    } catch (e) {
      debugPrint("Error updating note: $e");
    }
  }

  Future<void> deleteNote(Note note) async {
    debugPrint("Deleting note: ${note.id}");
    final token = await AuthService.getToken();
    if (token == null) return;

    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/notes/${note.id}'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint(
        "Delete note response: ${response.statusCode} ${response.body}",
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        _notes.removeWhere((n) => n.id == note.id);
        notifyListeners();
        debugPrint(
          "Note deleted locally. Notes left: ${_notes.map((n) => n.id).toList()}",
        );
      } else {
        debugPrint("Failed to delete note: ${response.body}");
      }
    } catch (e) {
      debugPrint("Error deleting note: $e");
    }
  }
}
