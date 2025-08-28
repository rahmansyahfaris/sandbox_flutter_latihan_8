import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:hsi_sandbox_latihan_4/widgets/back_nav_button.dart';
import 'package:hsi_sandbox_latihan_4/widgets/labeled_text_field.dart';
import 'models/user.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _register() async {
    final fullName = _fullNameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (fullName.isEmpty || email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please fill all fields")));
      return;
    }

    final usersBox = Hive.box<User>('usersBox');

    // Check for duplicate email
    User? existingUser;
    for (var user in usersBox.values) {
      if (user.email == email) {
        existingUser = user;
        break;
      }
    }

    if (existingUser != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Email is already registered")),
      );
      return;
    }

    if (existingUser != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Email is already registered")),
      );
      return;
    }

    // Generate unique ID
    final id = const Uuid().v4();

    // Create new user object
    final newUser = User(
      id: id,
      fullName: fullName,
      email: email,
      password: password,
    );

    // Save to Hive
    await usersBox.put(id, newUser);

    if (!mounted) return; // <- guard check

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Registration successful")));

    Navigator.pop(context); // go back to login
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text("Register", style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: 8),
            Text(
              "And start taking notes",
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 32),

            LabeledTextField(
              label: "Full Name",
              hint: "Example: John Doe",
              controller: _fullNameController,
            ),
            const SizedBox(height: 16),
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
                onPressed: _register,
                child: const Text("Register"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
