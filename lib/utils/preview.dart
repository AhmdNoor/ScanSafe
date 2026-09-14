// ignore_for_file: unused_field, deprecated_member_use

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:path_provider/path_provider.dart';
import 'package:scan_app/color/text_style.dart';

class OcrOutputBox extends StatefulWidget {
  final String userId;
  final String? docId;

  const OcrOutputBox({super.key, required this.userId, this.docId});

  @override
  State<OcrOutputBox> createState() => _OcrOutputBoxState();
}

class _OcrOutputBoxState extends State<OcrOutputBox> {
  Uint8List? _imageBytes;
  bool _ocrProcessed = false;

  @override
  void initState() {
    super.initState();
    _loadInitialImage(); // Load any initial image if available
  }

  /// Load and decode image from Firestore
  Future<void> _loadInitialImage() async {
    try {
      final doc = await _getLatestDocOnce();
      final base64 = doc.data()?['image_base64'];

      if (base64 != null && base64.isNotEmpty) {
        final bytes = base64Decode(base64);
        if (mounted) {
          setState(() => _imageBytes = bytes);
        }
      }
    } catch (e) {
      debugPrint('Image loading error: $e');
    }
  }

  /// Helper for getting latest doc if no docId provided
  Future<DocumentSnapshot<Map<String, dynamic>>> _getLatestDocOnce() async {
    if (widget.docId != null) {
      return FirebaseFirestore.instance
          .collection('users')
          .doc(widget.userId)
          .collection('history')
          .doc(widget.docId!)
          .get();
    } else {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.userId)
          .collection('history')
          .orderBy('timestamp', descending: true)
          .limit(1)
          .get();
      return snapshot.docs.first;
    }
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> get _targetDocStream {
    if (widget.docId != null) {
      return FirebaseFirestore.instance
          .collection('users')
          .doc(widget.userId)
          .collection('history')
          .doc(widget.docId!)
          .snapshots();
    } else {
      return FirebaseFirestore.instance
          .collection('users')
          .doc(widget.userId)
          .collection('history')
          .orderBy('timestamp', descending: true)
          .limit(1)
          .snapshots()
          .map((snap) => snap.docs.first);
    }
  }

  Future<void> _processOCROnce(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) async {
    if (_ocrProcessed) return;
    _ocrProcessed = true;

    try {
      final data = doc.data();
      final base64 = data?['image_base64'];

      if (base64 == null || base64.isEmpty) return;

      final bytes = base64Decode(base64);
      final tempDir = await getTemporaryDirectory();
      final tempFile = File('${tempDir.path}/temp_image.jpg');
      await tempFile.writeAsBytes(bytes);

      final inputImage = InputImage.fromFile(tempFile);
      final textRecognizer = TextRecognizer();
      final recognizedText = await textRecognizer.processImage(inputImage);
      await textRecognizer.close();

      final extractedText = recognizedText.text.trim();

      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.userId)
          .collection('history')
          .doc(doc.id)
          .update({'ingredients': extractedText});
    } catch (e) {
      debugPrint('OCR processing error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _targetDocStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data == null) {
          // 👉 First-time users: no document exists yet
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                colors: [
                  Colors.green.withOpacity(0.06),
                  Colors.green.withOpacity(0.03),
                ],
              ),
            ),
            child: Column(
              children: [
                Container(
                  height: 180,
                  width: double.infinity,
                  alignment: Alignment.center,
                  color: const Color(0xFFC9F4DD),
                  child: const Text(
                    "🖼️ Waiting for image...",
                    style: TextStyle(color: Colors.black54),
                  ),
                ),
                const SizedBox(height: 12),
                const Text("Upload a product image to begin analysis."),
              ],
            ),
          );
        }

        if (!snapshot.data!.exists) {
          // 👇 Optional: create a fallback doc or just show a placeholder
          return const SizedBox(); // Or handle differently
        }

        // ✅ If doc exists, continue normally
        final data = snapshot.data!.data()!;
        final base64 = data['image_base64'];
        final ingredients = (data['ingredients'] ?? '').toString().trim();
        final elements = (data['elements'] as List<dynamic>?)?.cast<String>();

        // 🔁 Update _imageBytes if new
        if (base64 != null && base64.isNotEmpty) {
          final decoded = base64Decode(base64);
          if (_imageBytes == null ||
              !_areUint8ListsEqual(_imageBytes!, decoded)) {
            _imageBytes = decoded;

            if (!_ocrProcessed && ingredients.isEmpty) {
              _processOCROnce(snapshot.data!);
            }
          }
        }

        // ✅ Now show image or tags
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              colors: [
                Colors.green.withOpacity(0.06),
                Colors.green.withOpacity(0.03),
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: _imageBytes != null
                      ? Image.memory(_imageBytes!, fit: BoxFit.contain)
                      : Container(
                          height: 180,
                          width: double.infinity,
                          alignment: Alignment.center,
                          color: const Color(0xFFC9F4DD),
                          child: const Text(
                            "🖼️ Waiting for image...",
                            style: TextStyle(color: Colors.black54),
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 16),
              if (elements != null && elements.isNotEmpty)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: elements.map((ingredient) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFC9F4DD),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(ingredient, style: AppTextStyles.label),
                    );
                  }).toList(),
                )
              else
                const Text(
                  "⏳ Extracting ingredients from image...",
                  style: TextStyle(color: Colors.black),
                ),
            ],
          ),
        );
      },
    );
  }

  // ✅ Light helper function (no need for extension)
  bool _areUint8ListsEqual(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
