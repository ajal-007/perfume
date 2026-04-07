import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final firstName = TextEditingController();
  final lastName = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirmPassword = TextEditingController();

  bool showPassword = false;
  bool showConfirmPassword = false;
  bool agree = false;

  InputDecoration inputStyle(String hint) {
    return InputDecoration(hintText: hint);
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AuthProvider>(context);

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 60),

            const Text(
              "Sign Up",
              style: TextStyle(fontSize: 28),
            ),

            const SizedBox(height: 30),

            /// 🔹 First + Last Name
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: firstName,
                    decoration: inputStyle("First Name"),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: lastName,
                    decoration: inputStyle("Last Name"),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            /// 🔹 Email
            TextField(
              controller: email,
              keyboardType: TextInputType.emailAddress,
              decoration: inputStyle("Email"),
            ),

            const SizedBox(height: 15),

            /// 🔹 Password
            TextField(
              controller: password,
              obscureText: !showPassword,
              decoration: inputStyle("Password").copyWith(
                suffixIcon: TextButton(
                  child: Text(showPassword ? "Hide" : "Show"),
                  onPressed: () {
                    setState(() => showPassword = !showPassword);
                  },
                ),
              ),
            ),

            const SizedBox(height: 15),

            /// 🔹 Confirm Password
            TextField(
              controller: confirmPassword,
              obscureText: !showConfirmPassword,
              decoration: inputStyle("Confirm Password").copyWith(
                suffixIcon: TextButton(
                  child: Text(showConfirmPassword ? "Hide" : "Show"),
                  onPressed: () {
                    setState(() =>
                        showConfirmPassword = !showConfirmPassword);
                  },
                ),
              ),
            ),

            const SizedBox(height: 15),

            /// 🔹 Privacy Checkbox
            Row(
              children: [
                Checkbox(
                  value: agree,
                  onChanged: (val) {
                    setState(() => agree = val!);
                  },
                ),
                const Expanded(
                  child: Text("I Agree with privacy and policy"),
                ),
              ],
            ),

            const SizedBox(height: 20),

            /// 🔹 Sign Up Button
            ElevatedButton(
              onPressed: provider.isLoading
                  ? null
                  : () async {
                      final fName = firstName.text.trim();
                      final lName = lastName.text.trim();
                      final emailText = email.text.trim();
                      final passwordText = password.text.trim();
                      final confirmText = confirmPassword.text.trim();

                      if (fName.isEmpty ||
                          lName.isEmpty ||
                          emailText.isEmpty ||
                          passwordText.isEmpty ||
                          confirmText.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("All fields required")),
                        );
                        return;
                      }

                      if (passwordText != confirmText) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text("Passwords do not match")),
                        );
                        return;
                      }

                      if (!agree) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text("Accept privacy policy")),
                        );
                        return;
                      }
await provider.signup(
  emailText,
  passwordText,
  fName,
  lName,
);

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content:
                              Text("Check your email to verify account"),
                        ),
                      );
                    },
              child: provider.isLoading
                  ? const CircularProgressIndicator()
                  : const Text("Sign up"),
            ),

            const SizedBox(height: 20),

            /// 🔹 Google Button
          

            const SizedBox(height: 20),

            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                "Already have an account? Sign in",
                style: TextStyle(
                  color: Theme.of(context).primaryColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}