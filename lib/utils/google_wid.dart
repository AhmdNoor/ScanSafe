// ignore_for_file: avoid_print, use_build_context_synchronously, await_only_futures, unnecessary_null_comparison

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../screens/home.dart';
import '../widgets/Snackbar.dart';

class GoogleSignInService {
  static final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  static Future<void> signInWithGoogle(BuildContext context) async {
    try {
      print('→ initializing Google Sign-In');
      await _googleSignIn.initialize(
        serverClientId:
            '1054204346646-v1lnnm5ocpbfom4nj246o38bl7pu11l8.apps.googleusercontent.com',
      );

      print('→ authenticating...');
      final account = await _googleSignIn.authenticate();
      if (account == null) {
        print('🛑 User canceled sign-in');
        showCustomSnackBar(
          context,
          '❌ Sign-in canceled by user',
          isError: true,
        );
        return;
      }

      print('→ fetching tokens...');
      final auth = await account.authentication;
      final credential = GoogleAuthProvider.credential(idToken: auth.idToken);

      print('→ signing in with Firebase...');
      final userCredential = await FirebaseAuth.instance.signInWithCredential(
        credential,
      );
      final user = userCredential.user;

      if (user == null) {
        print('❌ No user returned from Firebase');
        showCustomSnackBar(
          context,
          '❌ Sign-in failed: No user returned',
          isError: true,
        );
        return;
      }

      // 🔥 Save to Firestore
      final usersRef = FirebaseFirestore.instance.collection('users');
      await usersRef.doc(user.uid).set({
        'uid': user.uid,
        'displayName': user.displayName,
        'email': user.email,
        'photoURL': user.photoURL,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true)); // merge keeps existing data

      print('✅ User saved to Firestore: ${user.email}');
      showCustomSnackBar(context, '✅ Logged in successfully');

      // ✅ Navigate to Home Screen
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => HomeScreen(user: user)),
        (Route<dynamic> route) => false,
      );
    } catch (e) {
      print('❌ Google sign-in error: $e');
      showCustomSnackBar(context, '❌ Sign-in failed', isError: true);
    }
  }

  static Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
    await _googleSignIn.signOut();
    print('👋 Signed out of Google & Firebase');
  }
}
