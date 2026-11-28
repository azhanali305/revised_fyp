import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:fyp_revised/models/caregiver_model.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  static Future<void>? _googleInitialization;

  Future<UserCredential> signUp({
    required String email,
    required String password,
    String? name,
  }) async {
    final result = await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
    if (name != null && name.isNotEmpty) await result.user!.updateDisplayName(name);
    return _ensureProfile(result, name: name);
  }

  Future<UserCredential> signIn({required String email, required String password}) async {
    final result = await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
    return _ensureProfile(result);
  }

  Future<UserCredential?> signInWithGoogle() async {
    if (kIsWeb) {
      try {
        return await _ensureProfile(await _auth.signInWithPopup(GoogleAuthProvider()));
      } on FirebaseAuthException catch (e) {
        if (e.code == 'popup-closed-by-user') return null;
        rethrow;
      }
    }
    final google = GoogleSignIn.instance;
    try {
      await (_googleInitialization ??= google.initialize());
    } catch (_) {
      _googleInitialization = null;
      rethrow;
    }
    try {
      final account = await google.authenticate();
      final credential = GoogleAuthProvider.credential(idToken: account.authentication.idToken);
      return await _ensureProfile(await _auth.signInWithCredential(credential));
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }
  }

  Future<UserCredential> _ensureProfile(UserCredential result, {String? name}) async {
    final user = result.user!;
    final ref = FirebaseFirestore.instance.collection('caregivers').doc(user.uid);
    await FirebaseFirestore.instance.runTransaction((transaction) async {
      if ((await transaction.get(ref)).exists) return;
      final email = user.email!;
      final profile = CaregiverModel(uid: user.uid, email: email,
          name: name ?? user.displayName ?? email.split('@').first);
      transaction.set(ref, profile.toMap());
    });
    return result;
  }

  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      if (e.code != 'user-not-found') rethrow;
    }
  }

  Future<void> signOut() => _auth.signOut();
}
