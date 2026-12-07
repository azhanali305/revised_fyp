import 'package:fyp_revised/screens/caregiver/verify_email_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:fyp_revised/firebase_files/auth_service.dart';
import 'package:fyp_revised/screens/caregiver/caregiver_dashboard.dart';
import 'package:fyp_revised/screens/caregiver/permissions_instructions_page.dart';
import 'package:fyp_revised/screens/sign_in_screen.dart';
import 'package:fyp_revised/l10n/app_localizations.dart';
import 'package:fyp_revised/core/auth_errors.dart';

class CaregiverRegistrationPage extends StatefulWidget {
  const CaregiverRegistrationPage({super.key});

  @override
  State<CaregiverRegistrationPage> createState() =>
      _CaregiverRegistrationPageState();
}

class _CaregiverRegistrationPageState
    extends State<CaregiverRegistrationPage> {
  final _formKey = GlobalKey<FormState>();

  final AuthService authService = AuthService();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister({bool google = false}) async {
    if (!google && !_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);

    try {
      if (google) {
        final result = await authService.signInWithGoogle();
        if (result == null || !mounted) return;
        final user = result.user!;
        if (!await VerifyEmailPage.check(context, user)) return;
        if (!mounted) return;

        // Decide by whether a caregiver profile exists, not by isNewUser.
        final alreadyRegistered =
            await authService.caregiverProfileExists(user.uid);
        if (!mounted) return;

        if (alreadyRegistered) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const CaregiverDashboard()),
          );
          return;
        }

        // First time: create the profile (name comes from the Google
        // account), then fall through to the permissions page below.
        await authService.ensureProfile(result);
        if (!mounted) return;
      } else {
        final result = await authService.signUp(
            email: _emailController.text.trim(),
            password: _passwordController.text,
            name: _nameController.text.trim());
        if (!mounted) return;
        if (!await VerifyEmailPage.check(context, result.user!)) return;
      }
      if (!mounted) return;

      // After registering, show the permissions checklist first. Its
      // "continue" button then goes on to the caregiver dashboard.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (pageContext) => PermissionsInstructionsPage(
            onContinue: () => Navigator.pushReplacement(
              pageContext,
              MaterialPageRoute(
                builder: (_) => const CaregiverDashboard(),
              ),
            ),
          ),
        ),
      );
    } catch (e) {
      if (mounted) AuthErrors.showError(context, e);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.caregiverRegistration,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _nameController,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]')),
                  ],
                  decoration: InputDecoration(
                    label: Text(l10n.fullName),
                    errorMaxLines: 2,
                    prefixIcon: const Icon(Icons.person),
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.enterName;
                    }
                    if (!RegExp(r'^[a-zA-Z ]+$').hasMatch(value)) {
                      return l10n.nameOnlyContainLetters;
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _emailController,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    label: Text(l10n.email),
                    errorMaxLines: 2,
                    prefixIcon: const Icon(Icons.email),
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) =>
                      AuthErrors.validateEmail(context, value),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _passwordController,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    label: Text(l10n.password),
                    errorMaxLines: 2,
                    prefixIcon: const Icon(Icons.lock),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                  ),
                  validator: (value) =>
                      AuthErrors.validateNewPassword(context, value),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _confirmPasswordController,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  obscureText: _obscureConfirmPassword,
                  decoration: InputDecoration(
                    label: Text(l10n.confirmPassword),
                    errorMaxLines: 2,
                    prefixIcon: const Icon(Icons.lock_outline),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureConfirmPassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscureConfirmPassword = !_obscureConfirmPassword;
                        });
                      },
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AuthErrors.text(
                          context,
                          'Please confirm your password.',
                          'براہ کرم اپنے پاس ورڈ کی تصدیق کریں۔');
                    }
                    if (value != _passwordController.text) {
                      return l10n.passwordsDoMatch;
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _handleRegister,
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            l10n.register,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 18),
                          ),
                  ),
                ),

                const SizedBox(height: 16),

                OutlinedButton(
                  onPressed: _isSubmitting
                      ? null
                      : () => _handleRegister(google: true),
                  child: Text(
                    Localizations.localeOf(context).languageCode == "ur"
                        ? "گوگل کے ساتھ جاری رکھیں"
                        : "Continue with Google",
                  ),
                ),

                TextButton(
                  onPressed: _isSubmitting
                      ? null
                      : () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const SignInScreen()),
                          ),
                  child: Text(
                    l10n.alreadyHaveAccountSign,
                    textAlign: TextAlign.center,
                    maxLines: 2,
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