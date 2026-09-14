// ignore_for_file: avoid_print

import 'dart:io';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:path_provider/path_provider.dart';
import 'package:scan_app/service/helper.dart';

/// Immediately process OCR + Ingredient Analysis
Future<void> processOCRandAnalysisImmediately(
  String base64Image,
  String userId,
  String docId,
) async {
  try {
    // 🔄 Step 1: Decode the Base64 image
    final bytes = base64Decode(base64Image);

    // 🗂️ Step 2: Save the bytes to a temporary file
    final tempDir = await getTemporaryDirectory();
    final tempFile = File(
      '${tempDir.path}/temp_${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    await tempFile.writeAsBytes(bytes);

    // 🔍 Step 3: Create InputImage and run OCR
    final inputImage = InputImage.fromFile(tempFile);
    final recognizer = TextRecognizer();
    final RecognizedText recognizedText = await recognizer.processImage(
      inputImage,
    );
    await recognizer.close();

    final text = recognizedText.text.trim();
    if (text.isEmpty) {
      print('⚠️ No text detected in image');
      return;
    }

    // 📝 Step 4: Update Firestore with OCR result
    await FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('history')
        .doc(docId)
        .update({'ingredients': text});

    // 🤖 Step 5: Trigger Gemini or AI analysis
    await analyzeAndCache(userId, docId, text, null);

    print('✅ OCR + Analysis completed for $docId');
  } catch (e) {
    print('❌ OCR + Analysis failed: $e');
  }
}
