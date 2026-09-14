// ignore_for_file: use_build_context_synchronously, avoid_print, file_names

import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../screens/home.dart';
import '../service/process.dart';
import '../widgets/Snackbar.dart';

Future<void> performImageActionsBase64(
  BuildContext context,
  String documentId,
  String userId,
) async {
  try {
    // 1. Let user pick image
    final pickedImage = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );

    // 2. If selected
    if (pickedImage != null) {
      final bytes = await pickedImage.readAsBytes();
      final base64Image = base64Encode(bytes);

      // 3. Save image to Firestore (no OCR yet)
      final docRef = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('history')
          .add({
            'image_base64': base64Image,
            'timestamp': FieldValue.serverTimestamp(),
          });

      // 4. Show success snackbar
      showCustomSnackBar(context, '✅ Image saved to history');

      // 5. 🔄 Immediately trigger OCR and analysis (Gemini, etc.)
      await processOCRandAnalysisImmediately(base64Image, userId, docRef.id);

      // 6. Optional: navigate to refreshed home screen
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => HomeScreen(user: currentUser)),
        );
      }
    } else {
      showCustomSnackBar(context, '❌ No image selected', isError: true);
    }
  } catch (e) {
    print('Error in image upload: $e');
    showCustomSnackBar(
      context,
      '❌ Error selecting or saving image',
      isError: true,
    );
  }
}
