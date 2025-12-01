import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trackit_app/services/api_client.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final username = TextEditingController();
  final password = TextEditingController();
  bool isLoading = false;

  Future<void> signup() async {
    setState(() => isLoading = true);

    try {
      final response = await ApiClient.dio.post(
        "auth/signup/",
        data: {
          "username": username.text.trim(),
          "password": password.text.trim(),
        },
      );

      final data = response.data["data"];
      final accessToken = data["access"];
      final userId = data["user"]["id"].toString();

      ApiClient.setToken(accessToken);

      context.go("/home/");

    } catch (e) {
      _showError("Signup failed, username may already exist!");
    }

    setState(() => isLoading = false);
  }

  void _showError(String msg) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Signup Error"),
        content: Text(msg),
        actions: [
          TextButton(
            child: const Text("OK"),
            onPressed: () => Navigator.pop(context),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Spacer(),

            Text("Create Account",
                style: Theme.of(context).textTheme.headlineMedium),

            const SizedBox(height: 6),
            Text("Start managing your debts",
                style: Theme.of(context).textTheme.bodyMedium),

            const SizedBox(height: 30),

            TextField(
              controller: username,
              decoration: const InputDecoration(
                labelText: "Username",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 18),

            TextField(
              controller: password,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Password",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : signup,
                child: isLoading
                    ? const CircularProgressIndicator()
                    : const Text("Sign Up"),
              ),
            ),

            const Spacer(),
          ],
        ),
      ),
    );
  }
}
