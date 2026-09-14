// ignore_for_file: use_key_in_widget_constructors, use_build_context_synchronously, unnecessary_string_interpolations, unused_element

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../color/text_style.dart';
import '../widgets/Button.dart';
import '../widgets/CustomField.dart';
import '../widgets/Snackbar.dart';
import 'home.dart';
import 'login.dart';

class SignupScreen extends StatefulWidget {
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPassController = TextEditingController();

  bool _isLoading = false;

  void _showToast(String message) {
    Fluttertoast.showToast(msg: message, gravity: ToastGravity.BOTTOM);
  }

  Future<void> _signUpUser() async {
    if (!_formKey.currentState!.validate()) return;
    if (passwordController.text != confirmPassController.text) {
      showCustomSnackBar(context, "Passwords do not match", isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final UserCredential cred = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: emailController.text.trim(),
            password: passwordController.text.trim(),
          );

      final uid = cred.user!.uid;

      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'uid': uid,
        'displayName': nameController.text.trim(),
        'email': emailController.text.trim(),
        'photoURL': '',
        'createdAt': FieldValue.serverTimestamp(),
      });

      showCustomSnackBar(context, "Signup successful");

      await Future.delayed(const Duration(milliseconds: 1500));
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => HomeScreen(user: FirebaseAuth.instance.currentUser!),
        ),
        (Route<dynamic> route) => false,
      );
    } on FirebaseAuthException catch (e) {
      showCustomSnackBar(
        context,
        '${e.message ?? "Signup failed"}',
        isError: true,
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FCF9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Create Your Account',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.title,
                ),
                const SizedBox(height: 16),
                Text(
                  'Join to scan and track products with AI',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.subtitle,
                ),
                const SizedBox(height: 32),

                CustomTextField(
                  controller: nameController,
                  hintText: 'Full Name',
                  validator: (val) =>
                      val == null || val.isEmpty ? 'Enter your name' : null,
                ),
                const SizedBox(height: 16),

                CustomTextField(
                  controller: emailController,
                  hintText: 'Email',
                  keyboardType: TextInputType.emailAddress,
                  validator: (val) => val != null && val.contains('@')
                      ? null
                      : 'Enter valid email',
                ),
                const SizedBox(height: 16),

                CustomTextField(
                  controller: passwordController,
                  hintText: 'Password',
                  isPassword: true,
                  validator: (val) => val != null && val.length >= 6
                      ? null
                      : 'Password must be at least 6 characters',
                ),
                const SizedBox(height: 16),

                CustomTextField(
                  controller: confirmPassController,
                  hintText: 'Confirm Password',
                  isPassword: true,
                  validator: (val) =>
                      val != null && val == passwordController.text
                      ? null
                      : 'Passwords do not match',
                ),

                const SizedBox(height: 24),

                PrimaryButton(
                  label: _isLoading ? "Creating..." : 'Sign Up',
                  onTap: _isLoading ? null : _signUpUser,
                ),

                const SizedBox(height: 16),

                const SizedBox(height: 24),

                Center(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => LoginScreen()),
                      );
                    },
                    child: Text(
                      "Already have an account? Log In",
                      style: AppTextStyles.linkText,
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
