// lib/note_detail_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // ✅ import provider
import 'package:intl/intl.dart';
import 'models/note.dart';
import 'widgets/back_nav_button.dart';
import 'providers/notes_provider.dart'; // ✅ import our provider

class NoteDetailPage extends StatefulWidget {
  final String? id; // <-- make it nullable, null means "new note"

  const NoteDetailPage({super.key, this.id});

  @override
  State<NoteDetailPage> createState() => _NoteDetailPageState();
}


class _NoteDetailPageState extends State<NoteDetailPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for text fields
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();

  Note? _note; // Will hold the note if editing an existing one

  @override
  void initState() {
    super.initState();
    _loadNote();
  }

  void _loadNote() {
    if (widget.id != null) {
      // ✅ get provider
      final provider = Provider.of<NotesProvider>(context, listen: false);

      // Try to find the note by id
      try {
        _note = provider.notes.firstWhere((note) => note.id == widget.id);
      } catch (e) {
        _note = null; // no note found
      }

      // If found, populate controllers
      if (_note != null) {
        _titleController.text = _note!.title;
        _contentController.text = _note!.content;
      }
    }
  }

  Future<void> _saveNote() async {
    debugPrint("Saving note. Existing note? ${_note != null}");
    if (!_formKey.currentState!.validate()) return;

    final provider = Provider.of<NotesProvider>(context, listen: false);

    if (_note == null) {
      final newNote = Note(
        id: "", // placeholder, server will give real id
        title: _titleController.text,
        content: _contentController.text,
        lastEdited: DateTime.now(),
        userId: null, // or "" if your API requires a string
      );
      debugPrint("Creating new note: ${newNote.title}");
      await provider.addNote(newNote);
    } else {
      _note!
        ..title = _titleController.text
        ..content = _contentController.text
        ..lastEdited = DateTime.now();
      debugPrint("Updating note: ${_note!.id}");
      await provider.updateNote(_note!);
    }

    if (!mounted) return;
    FocusScope.of(context).unfocus();
    Navigator.pop(context);
  }

  Future<void> _deleteNote() async {
    if (_note != null) {
      final provider = Provider.of<NotesProvider>(context, listen: false);
      await provider.deleteNote(_note!); // pass Note, not String
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const BackNavButton(),
        elevation: 0,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFFEFEEF0)),
        ),
      ),
      body: Form(
        key: _formKey, // <-- use form to validate inputs
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // TITLE FIELD
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    hintText: "Add title...", // <-- grey placeholder
                    border: InputBorder.none, // <-- no borders
                  ),
                  style: Theme.of(context).textTheme.headlineLarge,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Title cannot be empty"; // <-- validation
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // CONTENT FIELD
                TextFormField(
                  controller: _contentController,
                  decoration: const InputDecoration(
                    hintText: "Write something...",
                    border: InputBorder.none,
                  ),
                  style: Theme.of(context).textTheme.bodyMedium,
                  maxLines: null, // <-- allow multiline
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(color: Color(0xFFEFEEF0), offset: Offset(0, -1)),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Last edited text
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 0, 0),
              child: Text(
                _note == null
                    ? "New note"
                    : "Last edited on ${DateFormat('HH.mm').format(_note!.lastEdited.toLocal())}",
                style: const TextStyle(
                  fontFamily: "Inter",
                  fontWeight: FontWeight.w400,
                  fontSize: 12,
                  height: 1.0,
                  letterSpacing: 0,
                  color: Colors.black,
                ),
              ),
            ),

            // Three-dots menu
            GestureDetector(
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                  ),
                  builder: (BuildContext context) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEFEEF0),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.close,
                                    size: 12,
                                    color: Color(0xFF827D89),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        // Mark as Finished = Save
                        ListTile(
                          leading: const Icon(
                            Icons.check,
                            color: Color(0xFF180E25),
                          ),
                          title: const Text(
                            "Save Note",
                            style: TextStyle(
                              fontFamily: "Inter",
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                              height: 1.4,
                              color: Color(0xFF180E25),
                            ),
                          ),
                          onTap: () {
                            _saveNote(); // <-- save on tap
                          },
                        ),
                        // Divider
                        SizedBox(
                          width: 328,
                          child: Divider(
                            thickness: 1,
                            color: Color(0xFFEFEEF0),
                          ),
                        ),
                        // Delete
                        ListTile(
                          leading: const Icon(
                            Icons.delete,
                            color: Color(0xFFCE3A54),
                          ),
                          title: const Text(
                            "Delete Note",
                            style: TextStyle(
                              fontFamily: "Inter",
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                              height: 1.4,
                              color: Color(0xFFCE3A54),
                            ),
                          ),
                          onTap: () {
                            Navigator.pop(context);
                            _deleteNote();
                          },
                        ),
                        const SizedBox(height: 32),
                      ],
                    );
                  },
                );
              },
              child: Container(
                width: 56,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFF394675),
                  borderRadius: BorderRadius.circular(0),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.more_horiz, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
