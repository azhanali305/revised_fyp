import 'package:fyp_revised/screens/caregiver/verify_email_page.dart';
import 'package:fyp_revised/screens/caregiver/permissions_instructions_page.dart';
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import "package:fyp_revised/firebase_files/auth_service.dart";
import "package:fyp_revised/screens/caregiver/caregiver_dashboard.dart";
import "package:fyp_revised/core/lang_text_scale.dart";
import "package:fyp_revised/core/auth_errors.dart";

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

  Future<void> _handleSignIn({bool google = false}) async {
    if (!google && !_signInFormKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);

    try {
      final result = google
          ? await authService.signInWithGoogle()
          : await authService.signIn(email: _emailController.text.trim(), password: _passwordController.text);
      if (result == null) return;
      if (!mounted) return;

      if (!await VerifyEmailPage.check(context, result.user!)) return;
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (pageContext) => result.additionalUserInfo?.isNewUser == true
              ? PermissionsInstructionsPage(onContinue: () => Navigator.pushReplacement(
                  pageContext, MaterialPageRoute(builder: (_) => const CaregiverDashboard())))
              : const CaregiverDashboard(),
        ),
      );
    } catch (e) {
      if (mounted) AuthErrors.showError(context, e);
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();
    final invalid = AuthErrors.validateEmail(context, email);
    if (invalid != null) {
      AuthErrors.show(context, invalid);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);
    try {
      await authService.resetPassword(email);
      if (mounted) _showResetSent();
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      // Show the same message so nobody can find out which emails exist.
      if (e.code == 'user-not-found') {
        _showResetSent();
      } else {
        AuthErrors.showError(context, e);
      }
    } catch (e) {
      if (mounted) AuthErrors.showError(context, e);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showResetSent() {
    AuthErrors.show(
      context,
      AuthErrors.text(
          context,
          'If an account exists, check your inbox for a reset link.',
          'اگر اکاؤنٹ موجود ہے تو ری سیٹ لنک کے لیے اپنا ان باکس دیکھیں۔'),
      isError: false,
    );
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

      // Scrollable, so the keyboard and error text never cause an overflow.
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _signInFormKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _emailController,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  validator: (value) =>
                      AuthErrors.validateEmail(context, value),
                  keyboardType:
                      TextInputType.emailAddress,
                  decoration:
                      const InputDecoration(
                    label: BilingualLine('Email', 'ای میل'),
                    hintText:
                        'example@gmail.com',
                    errorMaxLines: 2,
                    prefixIcon:
                        Icon(Icons.email),
                    border:
                        OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 20),

                TextFormField(
                  controller:
                      _passwordController,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  validator: (value) =>
                      AuthErrors.validatePassword(context, value),
                  obscureText: true,
                  decoration:
                      const InputDecoration(
                    label: BilingualLine("Password", "پاس ورڈ"),
                    errorMaxLines: 2,
                    prefixIcon:
                        Icon(Icons.lock),
                    border:
                        OutlineInputBorder(),
                  ),
                ),

                TextButton(onPressed: _isSubmitting ? null : _resetPassword,
                    child: const BilingualLine('Forgot password?', 'پاس ورڈ بھول گئے؟')),
                // OutlinedButton(onPressed: _isSubmitting ? null : () => _handleSignIn(google: true),
                //     child: const BilingualLine('Continue with Google', 'گوگل کے ساتھ جاری رکھیں')),
                // const SizedBox(height: 20),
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
      ),
    );
  }
}