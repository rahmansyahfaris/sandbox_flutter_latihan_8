import 'package:flutter/material.dart';
import 'package:hsi_sandbox_latihan_4/widgets/note_card.dart';
import 'note_detail_page.dart'; // <-- for adding/editing notes
import 'models/logged_in_user.dart';
import 'package:provider/provider.dart'; // ✅ for Consumer
import 'providers/notes_provider.dart'; // ✅ our provider

class NoteListPage extends StatelessWidget {
  const NoteListPage({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: Consumer<NotesProvider>(
        builder: (context, notesProvider, _) {
          // filter notes for the logged in user
          final notes =
              notesProvider.notes
                  .where((note) => note.userId == loggedInUser?.id)
                  .toList();

          // ✅ Empty state when no notes exist for this user
          if (notes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    "assets/images/undraw_idea_hz8b_1.png",
                    width: 245,
                    height: 219,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    "Start Your Journey",
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Every big step starts with a small step.\n"
                    "Note your first idea and start\n"
                    "your journey!",
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          // ✅ Otherwise show the grid of notes
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Welcome ${loggedInUser?.fullName ?? ''}",
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    children:
                        notes.map((note) => NoteCard(note: note)).toList(),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // ✅ Navigate to NoteDetailPage for a new note
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const NoteDetailPage()),
          );
        },
        backgroundColor: const Color(0xFF394675),
        elevation: 3,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
