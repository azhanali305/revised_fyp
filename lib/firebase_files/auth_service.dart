import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:fyp_revised/models/caregiver_model.dart';

class AuthService {
  final  FirebaseAuth _auth = FirebaseAuth.instance;
  // static Future<void>? _googleInitialization;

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

// Future<UserCredential?> signWithGoogle() async {
//   final google = GoogleSignIn.instance;

//   try {
//     debugPrint('Initializing Google Sign-In...');

//     await (_googleInitialization ??= google.initialize(
//       serverClientId:
//           '556486230879-2vri5ps6890mg5n1dqcngneqbq3eok1s.apps.googleusercontent.com',
//     ));

//     debugPrint('Google Sign-In initialized.');

//     final GoogleSignInAccount gUser = await google.authenticate();

//     debugPrint('Google account authenticated: ${gUser.email}');

//     final GoogleSignInAuthentication gAuth = gUser.authentication;

//     debugPrint('ID Token available: ${gAuth.idToken != null}');

//     final credential = GoogleAuthProvider.credential(
//       idToken: gAuth.idToken,
//     );

//     debugPrint('Signing in with Firebase...');

//     final result = await _auth.signInWithCredential(credential);

//     debugPrint('Firebase authentication successful.');

//     return await _ensureProfile(result);
//   } on GoogleSignInException catch (e) {
//     debugPrint('Google Sign-In Exception: $e');

//     if (e.code == GoogleSignInExceptionCode.canceled) {
//       return null;
//     }

//     rethrow;
//   } catch (e, stackTrace) {
//     debugPrint('Authentication Error: $e');
//     debugPrint('$stackTrace');
//     rethrow;
//   }
// }

signInWithGoogle() async {

  final GoogleSignInAccount? gUser = await GoogleSignIn().signIn();

  if(gUser == null) return;
  final GoogleSignInAuthentication gAuth = await gUser.authentication;

  final credential = GoogleAuthProvider.credential(
    accessToken: gAuth.accessToken,
    idToken: gAuth.idToken,
  );

  return await _auth.signInWithCredential(credential);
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
