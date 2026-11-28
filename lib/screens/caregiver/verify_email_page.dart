import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp_revised/core/lang_text_scale.dart';

class VerifyEmailPage extends StatefulWidget {
  const VerifyEmailPage({super.key, required this.user});

  final User user;

  static Future<bool> check(BuildContext context, User user) async {
    if (user.emailVerified) return true;
    final verified = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => VerifyEmailPage(user: user)),
    );
    final auth = FirebaseAuth.instance;
    if (auth.currentUser?.uid != user.uid) return false;
    if (verified == true && auth.currentUser?.emailVerified == true) return true;
    await auth.signOut();
    return false;
  }

  @override
  State<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage> {
  bool _busy = false;
  Widget? _status;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _run(send: true);
    });
  }

  Future<void> _run({required bool send}) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final auth = FirebaseAuth.instance;
      await widget.user.reload();
      final user = auth.currentUser;
      if (user == null || user.uid != widget.user.uid) {
        if (mounted) Navigator.pop(context, false);
        return;
      }
      if (user.emailVerified) {
        await user.getIdToken(true);
        if (mounted) Navigator.pop(context, true);
        return;
      }
      if (send) await user.sendEmailVerification();
      _status = send
          ? const BilingualLine('Verification email sent. Check your inbox or spam folder.',
              'تصدیقی ای میل بھیج دی گئی ہے۔ ان باکس یا اسپام فولڈر دیکھیں۔')
          : const BilingualLine('Open the email link, then check again.',
              'ای میل میں لنک کھولیں اور دوبارہ چیک کریں۔');
    } on FirebaseAuthException catch (e) {
      _status = e.code == 'too-many-requests'
          ? const BilingualLine('Please wait before trying again.', 'دوبارہ کوشش کرنے سے پہلے انتظار کریں۔')
          : const BilingualLine('Check your connection and try again.', 'اپنا انٹرنیٹ چیک کریں اور دوبارہ کوشش کریں۔');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const BilingualLine('Verify your email', 'اپنی ای میل کی تصدیق کریں')),
      body: ListView(padding: const EdgeInsets.all(24), children: [
        SelectableText(widget.user.email ?? ''),
        const SizedBox(height: 16),
        if (_status != null) Semantics(liveRegion: true, child: _status!),
        if (_busy) const LinearProgressIndicator(),
        const SizedBox(height: 24),
        ElevatedButton(onPressed: _busy ? null : () => _run(send: false),
            child: const BilingualLine('I’ve verified my email', 'میں نے ای میل کی تصدیق کر لی ہے')),
        TextButton(onPressed: _busy ? null : () => _run(send: true),
            child: const BilingualLine('Resend email', 'ای میل دوبارہ بھیجیں')),
      ]),
    );
  }
}
