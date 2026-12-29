import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:spoonshare/utils/ds.dart';

void _show(BuildContext context, String message, Color bg, IconData icon) {
  final m = ScaffoldMessenger.of(context);
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(
    backgroundColor: bg,
    margin: const EdgeInsets.fromLTRB(DS.s16, 0, DS.s16, DS.s16),
    duration: const Duration(seconds: 3),
    content: Row(children: [
      Icon(icon, color: Colors.white, size: 20),
      const SizedBox(width: DS.s12),
      Expanded(child: Text(message, style: DS.body(14, w: FontWeight.w600, c: Colors.white))),
    ]),
  ));
}

void showSuccessSnackbar(BuildContext context, String message) =>
    _show(context, message, DS.leaf, Icons.check_circle_rounded);

void showErrorSnackbar(BuildContext context, String message) =>
    _show(context, message, DS.chili, Icons.error_rounded);

/// Plain-language text for Firebase auth failures.
String authMessage(Object e) {
  if (e is FirebaseAuthException) {
    switch (e.code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Wrong email or password.';
      case 'email-already-in-use':
        return 'That email is already registered. Try logging in.';
      case 'weak-password':
        return 'Choose a stronger password (at least 6 characters).';
      case 'invalid-email':
        return 'That email address looks invalid.';
      case 'network-request-failed':
        return 'No internet connection. Check your network and retry.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a bit and try again.';
    }
  }
  debugPrint('authMessage: unhandled ${e.runtimeType}: $e');
  if (e is FirebaseException && e.code == 'permission-denied') {
    return 'Permission denied by the database. Check Firestore rules.';
  }
  return 'Something went wrong. Please try again.';
}
