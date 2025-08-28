import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hsi_sandbox_latihan_4/models/note.dart';
import 'package:hsi_sandbox_latihan_4/widgets/note_card.dart';
import 'note_detail_page.dart'; // <-- for adding/editing notes
import 'models/logged_in_user.dart';

class NoteListPage extends StatelessWidget {
  const NoteListPage({super.key});

  @override
  Widget build(BuildContext context) {
    // listen to the notes box
    final notesBox = Hive.box<Note>('notesBox');

    return Scaffold(
      body: ValueListenableBuilder(
        valueListenable: notesBox.listenable(),
        builder: (context, Box<Note> box, _) {
          if (box.isEmpty) {
            // ✅ Empty state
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

          // Filter notes for the currently logged in user
          final notes =
              box.values
                  .where((note) => note.userId == loggedInUser?.id)
                  .toList();

          // ✅ Empty state based on filtered notes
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
                    children: notes.map((note) => NoteCard(note: note)).toList(),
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
