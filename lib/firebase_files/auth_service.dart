import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:fyp_revised/models/caregiver_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<UserCredential> signUp({
    required String email,
    required String password,
    String? name,
  }) async {
    final result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(), password: password);
    if (name != null && name.isNotEmpty) {
      await result.user!.updateDisplayName(name);
    }
    return _ensureProfile(result, name: name);
  }

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    final result = await _auth.signInWithEmailAndPassword(
        email: email.trim(), password: password);
    return _ensureProfile(result);
  }

  /// Signs in with Google. Does NOT create a caregiver profile; each screen
  /// decides what to do (register creates it, sign in rejects if missing).
  Future<UserCredential?> signInWithGoogle() async {
    final GoogleSignInAccount? gUser = await GoogleSignIn().signIn();
    if (gUser == null) return null;

    final GoogleSignInAuthentication gAuth = await gUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: gAuth.accessToken,
      idToken: gAuth.idToken,
    );
    return _auth.signInWithCredential(credential);
  }

  Future<bool> caregiverProfileExists(String uid) async {
    final doc = await FirebaseFirestore.instance
        .collection('caregivers')
        .doc(uid)
        .get();
    return doc.exists;
  }

  Future<UserCredential> ensureProfile(UserCredential result, {String? name}) =>
      _ensureProfile(result, name: name);

  /// Used when someone tries to *sign in* with Google but has no caregiver
  /// profile. Firebase Auth may already have created an auth user for them,
  /// so remove it (only if it was just created) and sign out.
  Future<void> discardGoogleSignIn(UserCredential result) async {
    try {
      if (result.additionalUserInfo?.isNewUser == true) {
        await result.user?.delete();
      }
    } catch (_) {}
    await signOut();
  }

  Future<UserCredential> _ensureProfile(UserCredential result,
      {String? name}) async {
    final user = result.user!;
    final ref =
        FirebaseFirestore.instance.collection('caregivers').doc(user.uid);
    await FirebaseFirestore.instance.runTransaction((transaction) async {
      if ((await transaction.get(ref)).exists) return;
      final email = user.email!;
      final profile = CaregiverModel(
        uid: user.uid,
        email: email,
        name: name ?? user.displayName ?? email.split('@').first,
      );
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

  Future<void> signOut() async {
    await GoogleSignIn().signOut();
    await _auth.signOut();
  }
}