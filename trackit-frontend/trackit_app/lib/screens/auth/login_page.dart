import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trackit_app/services/api_client.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final username = TextEditingController();
  final password = TextEditingController();
  bool isLoading = false;

  Future<void> login() async {
    setState(() => isLoading = true);

    try {
      final response = await ApiClient.dio.post(
        "auth/login/",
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
      _showError("Invalid username or password");
    }

    setState(() => isLoading = false);
  }

  void _showError(String msg) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Login Failed"),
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
      resizeToAvoidBottomInset: true,
      body: Padding(
        padding: const EdgeInsets.all(26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Spacer(),

            Text("Welcome Back!",
                style: Theme.of(context).textTheme.headlineMedium),

            const SizedBox(height: 6),
            Text("Login to continue",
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
                onPressed: isLoading ? null : login,
                child: isLoading
                    ? const CircularProgressIndicator()
                    : const Text("Login"),
              ),
            ),

            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("New user? "),
                InkWell(
                  onTap: () => context.go("/signup"),
                  child: const Text(
                    "Create account",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                )
              ],
            ),

            const Spacer()
          ],
        ),
      ),
    );
  }
}
