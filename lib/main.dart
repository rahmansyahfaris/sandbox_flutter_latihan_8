// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'login_page.dart';
import 'note_list_page.dart';
import 'theme/app_theme.dart';
import 'providers/notes_provider.dart';
import 'services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NotesProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Catatan App',
        theme: AppTheme.lightTheme,
        // 👇 Start with a splash checker
        home: const AuthChecker(),
      ),
    );
  }
}

/// This widget decides whether to show Login or Notes based on stored token
class AuthChecker extends StatefulWidget {
  const AuthChecker({super.key});

  @override
  State<AuthChecker> createState() => _AuthCheckerState();
}

class _AuthCheckerState extends State<AuthChecker> {
  String? _token;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final token = await AuthService.getToken();
    debugPrint("Startup token: $token"); // 👈 helpful debug
    setState(() {
      _token = token;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      // Simple splash while checking token
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // If token exists -> NoteListPage, else -> LoginPage
    return _token != null ? const NoteListPage() : const LoginPage();
  }
}
