import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Validation, friendly error messages and snack bars for the auth screens,
/// in English or Urdu.
class AuthErrors {
  const AuthErrors._();

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  // The user closed the Google sign-in window. This is not an error.
  static const _cancelCodes = {
    'canceled',
    'cancelled-popup-request',
    'popup-closed-by-user',
    'web-context-canceled',
    'sign_in_canceled',
  };

  static String text(BuildContext context, String en, String ur) =>
      Localizations.localeOf(context).languageCode == 'ur' ? ur : en;

  // ---------------- Field validation ----------------

  static String? validateEmail(BuildContext context, String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) {
      return text(context, 'Please enter your email address.',
          'براہ کرم اپنا ای میل پتہ درج کریں۔');
    }
    if (!_emailPattern.hasMatch(email)) {
      return text(
          context,
          'Please enter a valid email, e.g. name@example.com',
          'درست ای میل درج کریں، مثلاً name@example.com');
    }
    return null;
  }

  /// For signing in: only checks that a password was typed.
  static String? validatePassword(BuildContext context, String? value) {
    if (value == null || value.isEmpty) {
      return text(context, 'Please enter your password.',
          'براہ کرم اپنا پاس ورڈ درج کریں۔');
    }
    return null;
  }

  /// For registration: also checks the minimum length.
  static String? validateNewPassword(BuildContext context, String? value) {
    final missing = validatePassword(context, value);
    if (missing != null) return missing;
    if (value!.length < 6) {
      return text(context, 'Password must be at least 6 characters.',
          'پاس ورڈ کم از کم 6 حروف کا ہونا چاہیے۔');
    }
    return null;
  }

  // ---------------- Server errors ----------------

  /// Returns a friendly message, or null if the user simply cancelled.
  static String? message(BuildContext context, Object error) {
    var code = '';
    if (error is FirebaseException) {
      code = error.code;
    } else if (error is PlatformException) {
      code = error.code;
    } else if (error is SocketException || error is TimeoutException) {
      code = 'network-request-failed';
    }

    if (_cancelCodes.contains(code) ||
        error.toString().contains('GoogleSignInExceptionCode.canceled')) {
      return null;
    }

    switch (code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
      case 'INVALID_LOGIN_CREDENTIALS':
        return text(context, 'Incorrect email or password. Please try again.',
            'ای میل یا پاس ورڈ غلط ہے۔ دوبارہ کوشش کریں۔');
      case 'invalid-email':
        return text(context, 'This email address is not valid.',
            'یہ ای میل پتہ درست نہیں ہے۔');
      case 'user-disabled':
        return text(
            context,
            'This account has been disabled. Please contact support.',
            'یہ اکاؤنٹ غیر فعال کر دیا گیا ہے۔ سپورٹ سے رابطہ کریں۔');
      case 'email-already-in-use':
        return text(
            context,
            'An account with this email already exists. Please sign in.',
            'اس ای میل سے اکاؤنٹ پہلے سے موجود ہے۔ سائن ان کریں۔');
      case 'weak-password':
      case 'password-does-not-meet-requirements':
        return text(
            context,
            'This password is too weak. Please choose a stronger one.',
            'یہ پاس ورڈ کمزور ہے۔ زیادہ مضبوط پاس ورڈ منتخب کریں۔');
      case 'too-many-requests':
        return text(
            context,
            'Too many attempts. Please wait a few minutes and try again.',
            'بہت زیادہ کوششیں ہو چکی ہیں۔ چند منٹ بعد دوبارہ کوشش کریں۔');
      case 'network-request-failed':
      case 'network_error':
      case 'unavailable':
        return text(
            context,
            'No internet connection. Please check your network and try again.',
            'انٹرنیٹ کنکشن دستیاب نہیں۔ اپنا نیٹ ورک چیک کر کے دوبارہ کوشش کریں۔');
      case 'operation-not-allowed':
        return text(context, 'This sign-in method is currently unavailable.',
            'سائن ان کا یہ طریقہ فی الحال دستیاب نہیں ہے۔');
      case 'account-exists-with-different-credential':
        return text(
            context,
            'This email is registered with a different sign-in method.',
            'یہ ای میل سائن ان کے کسی دوسرے طریقے سے رجسٹرڈ ہے۔');
      case 'sign_in_failed':
        return text(
            context,
            'Google sign-in could not be completed. Please try again.',
            'گوگل سائن ان مکمل نہیں ہو سکا۔ دوبارہ کوشش کریں۔');
      default:
        return text(context, 'Something went wrong. Please try again.',
            'کچھ غلط ہو گیا۔ دوبارہ کوشش کریں۔');
    }
  }

  // ---------------- Snack bars ----------------

  static void showError(BuildContext context, Object error) {
    // Technical details go to the console only, never to the user.
    debugPrint('Auth error: $error');
    final friendly = message(context, error);
    if (friendly != null) show(context, friendly);
  }

  static void show(BuildContext context, String message,
      {bool isError = true}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          backgroundColor:
              isError ? Colors.red.shade700 : Colors.green.shade700,
          duration: const Duration(seconds: 4),
          content: Row(
            children: [
              Icon(
                isError
                    ? Icons.error_outline_rounded
                    : Icons.check_circle_outline_rounded,
                color: Colors.white,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(message,
                    style: const TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      );
  }
}