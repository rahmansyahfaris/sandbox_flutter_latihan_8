import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart'; // ✅ Import provider
import 'models/user.dart';
import 'models/note.dart';
import 'login_page.dart';
import 'theme/app_theme.dart';
import 'providers/notes_provider.dart'; // ✅ We will create this file

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Register adapters
  Hive.registerAdapter(UserAdapter());
  Hive.registerAdapter(NoteAdapter());

  // Open boxes
  await Hive.openBox<User>('usersBox');
  await Hive.openBox<Note>('notesBox');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ✅ Wrap MaterialApp with MultiProvider
    // This way we can add multiple providers later (e.g., UsersProvider, ThemeProvider, etc.)
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => NotesProvider(), // ✅ Our notes state manager
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Catatan App',
        theme: AppTheme.lightTheme,
        home: const LoginPage(),
      ),
    );
  }
}
