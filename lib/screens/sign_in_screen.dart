// Place this file at:
// lib/screens/sign_in_screen.dart
//
// Language: app bar title, field labels, and the submit button are
// bilingual. Hints, validation errors, and the sign-in-failed SnackBar
// stay English-only — same reasoning as caregiver_registration_page.dart
// (tight, single-line spaces; transient toast).

import "package:flutter/material.dart";
import "package:fyp_revised/firebase_files/auth_service.dart";
import "package:fyp_revised/screens/caregiver/caregiver_dashboard.dart";
import "package:fyp_revised/core/lang_text_scale.dart";

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _signInFormKey = GlobalKey<FormState>();

  final TextEditingController _emailController =
      TextEditingController();

  final TextEditingController _passwordController =
      TextEditingController();

  final AuthService authService = AuthService();

  bool _isSubmitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    if (!_signInFormKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      await authService.signIn(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      if (!mounted) return;

      // Login -> Caregiver Dashboard
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const CaregiverDashboard(),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Sign in failed: $e"),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const BilingualLine(
          "Sign In",
          "سائن ان کریں",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),

        // Back button
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
        ),
        child: Form(
          key: _signInFormKey,
          child: Column(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [
              TextFormField(
                controller: _emailController,
                validator: (value) {
                  if (value == null ||
                      value.isEmpty) {
                    return "Email is required";
                  }

                  return null;
                },
                keyboardType:
                    TextInputType.emailAddress,
                decoration:
                    InputDecoration(
                  label: const BilingualLine('Email', 'ای میل'),
                  hintText:
                      'example@gmail.com',
                  prefixIcon:
                      const Icon(Icons.email),
                  border:
                      const OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller:
                    _passwordController,
                validator: (value) {
                  if (value == null ||
                      value.isEmpty) {
                    return "Password is required";
                  }

                  return null;
                },
                obscureText: true,
                decoration:
                    InputDecoration(
                  label: const BilingualLine("Password", "پاس ورڈ"),
                  prefixIcon:
                      const Icon(Icons.lock),
                  border:
                      const OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              Padding(
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 45,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSubmitting
                        ? null
                        : _handleSignIn,
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child:
                                CircularProgressIndicator(
                              strokeWidth: 2.5,
                            ),
                          )
                        : const BilingualLine(
                            "Log In",
                            "لاگ ان کریں",
                            textAlign: TextAlign.center,
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
