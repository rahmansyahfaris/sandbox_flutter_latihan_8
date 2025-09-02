import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import '../models/note.dart';

/// NotesProvider is our state manager for notes.
/// It talks to Hive (persistent storage) AND notifies the UI when data changes.
class NotesProvider extends ChangeNotifier {
  // Private list of notes (only this class can change it)
  List<Note> _notes = [];

  // Reference to Hive box (our local database)
  final Box<Note> _box = Hive.box<Note>('notesBox');

  // Public getter so widgets can access the notes
  List<Note> get notes => _notes;

  // Constructor: runs when NotesProvider is created
  NotesProvider() {
    _loadNotes(); // load notes from Hive into memory
  }

  /// Loads all notes from Hive into _notes
  void _loadNotes() {
    _notes = _box.values.toList();
    notifyListeners(); // ✅ tells the UI to rebuild
  }

  /// Add a new note
  Future<void> addNote(Note note) async {
    await _box.put(note.id, note); // save into Hive
    _loadNotes(); // refresh the in-memory list + update UI
  }

  /// Update an existing note
  Future<void> updateNote(Note note) async {
    await note.save(); // HiveObject has save()
    _loadNotes();
  }

  /// Delete a note
  Future<void> deleteNote(Note note) async {
    await note.delete(); // HiveObject has delete()
    _loadNotes();
  }
}
