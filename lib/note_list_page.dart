// lib/note_list_page.dart
import 'package:flutter/material.dart';
import 'package:hsi_sandbox_latihan_4/widgets/note_card.dart';
import 'note_detail_page.dart'; // <-- for adding/editing notes
import 'package:provider/provider.dart'; // ✅ for Consumer
import 'providers/notes_provider.dart'; // ✅ our provider
import 'services/auth_service.dart';
import 'login_page.dart'; // because we need to navigate back

class NoteListPage extends StatefulWidget {
  const NoteListPage({super.key});

  @override
  State<NoteListPage> createState() => _NoteListPageState();
}

class _NoteListPageState extends State<NoteListPage> {
  @override
  void initState() {
    super.initState();
    if (!mounted) return;
    // fetch notes as soon as the page loads
    Future.microtask(
      () =>
          Provider.of<NotesProvider>(
            context,
            listen: false,
          ).fetchNotesFromApi(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<NotesProvider>(
        builder: (context, notesProvider, _) {
          if (notesProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (notesProvider.errorMessage != null) {
            // 👈 error state
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    notesProvider.errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      notesProvider.fetchNotesFromApi(); // retry
                    },
                    child: const Text("Retry"),
                  ),
                ],
              ),
            );
          }

          // filter notes for the logged in user
          final notes = notesProvider.notes;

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
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      await notesProvider.fetchNotesFromApi();
                    },
                    child: GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      children:
                          notes.map((note) => NoteCard(note: note)).toList(),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      appBar: AppBar(
        title: Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 0, 0),
          child: Text("Your Notes", style: Theme.of(context).textTheme.headlineLarge),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFFEFEEF0)),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService.logout(); // delete the token
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                  (route) => false, // remove all previous pages
                );
              }
            },
          ),
        ],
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
