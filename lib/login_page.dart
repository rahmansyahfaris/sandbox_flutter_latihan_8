import 'package:flutter/material.dart';
import 'package:hsi_sandbox_latihan_4/widgets/labeled_text_field.dart';
import 'note_list_page.dart';
import 'register_page.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/logged_in_user.dart';
import 'models/user.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 60),
            Text(
              "Let’s Login",
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 8),
            Text(
              "Add notes to your ideas",
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 32),
            LabeledTextField(
              label: "Email Address",
              hint: "example@mail.com",
              controller: _emailController,
            ),
            const SizedBox(height: 16),
            LabeledTextField(
              label: "Password",
              hint: "*******",
              obscureText: true,
              controller: _passwordController,
            ),
            const SizedBox(height: 56),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final email = _emailController.text.trim();
                  final password = _passwordController.text;

                  if (email.isEmpty || password.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Please enter email and password"),
                      ),
                    );
                    return;
                  }

                  final usersBox = Hive.box<User>('usersBox');

                  // Find user with matching email
                  User? foundUser;
                  for (var user in usersBox.values) {
                    if (user.email == email) {
                      foundUser = user;
                      break;
                    }
                  }

                  if (foundUser == null) {
                    // No user with that email
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("User not registered")),
                    );
                    return;
                  }

                  if (foundUser.password != password) {
                    // Wrong password
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Incorrect password")),
                    );
                    return;
                  }

                  if (foundUser.password == password) {
                    // ✅ store the logged in user
                    loggedInUser = foundUser;

                    // ✅ go to notes page (keep back button so you can return to login if you want)
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const NoteListPage()),
                    );
                  }
                },
                child: const Text("Login"),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => RegisterPage(), // no const
                    ),
                  );
                },
                child: const Text(
                  "Don't have any account? Register here",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: "Inter",
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    height: 1.4,
                    color: Color(0xFF394675),
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
