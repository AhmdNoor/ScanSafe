// ignore_for_file: deprecated_member_use

import 'dart:convert';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../service/process.dart';
import '../widgets/Snackbar.dart';

class CameraPreviewScreen extends StatefulWidget {
  final CameraDescription camera;
  final String documentId;
  final String userId;

  const CameraPreviewScreen({
    super.key,
    required this.camera,
    required this.documentId,
    required this.userId,
  });

  @override
  State<CameraPreviewScreen> createState() => _CameraPreviewScreenState();
}

class _CameraPreviewScreenState extends State<CameraPreviewScreen>
    with SingleTickerProviderStateMixin {
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;
  bool _isProcessing = false;
  String _statusMessage = "";

  late AnimationController _animController;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = CameraController(
      widget.camera,
      ResolutionPreset.high,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
    _initializeControllerFuture = _controller.initialize();

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _captureAndSaveImage() async {
    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
      _statusMessage = "📷 Capturing image...";
    });

    try {
      _animController.repeat(reverse: true);
      await _initializeControllerFuture;

      final image = await _controller.takePicture();
      HapticFeedback.mediumImpact();
      await SystemSound.play(SystemSoundType.click);

      setState(() {
        _statusMessage = "💾 Encoding image...";
      });

      final bytes = await File(image.path).readAsBytes();
      final base64Image = base64Encode(bytes);

      setState(() {
        _statusMessage = "☁️ Saving to cloud...";
      });

      final docRef = await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.userId)
          .collection('history')
          .add({
            'image_base64': base64Image,
            'timestamp': FieldValue.serverTimestamp(),
          });

      setState(() {
        _statusMessage = "🤖 Running analysis...";
      });

      await processOCRandAnalysisImmediately(
        base64Image,
        widget.userId,
        docRef.id,
      );

      if (!mounted) return;

      showCustomSnackBar(context, '✅ Image captured & analyzed');
      Navigator.pop(context);
    } catch (e) {
      debugPrint('Capture error: $e');
      if (!mounted) return;
      showCustomSnackBar(
        context,
        '❌ Failed to capture or process image',
        isError: true,
      );
    } finally {
      _animController.stop();
      setState(() {
        _isProcessing = false;
        _statusMessage = "";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Capture Ingredient Image')),
      body: FutureBuilder<void>(
        future: _initializeControllerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          return Stack(
            children: [
              CameraPreview(_controller),

              // 🔄 Overlay while processing
              if (_isProcessing)
                Container(
                  color: Colors.black.withOpacity(0.5),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 3,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _statusMessage,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),

      // 🔘 Animated capture button
      floatingActionButton: ScaleTransition(
        scale: _scaleAnim,
        child: FloatingActionButton(
          onPressed: _isProcessing ? null : _captureAndSaveImage,
          backgroundColor: _isProcessing
              ? Colors.grey
              : const Color(0xFF14D87A),
          child: const Icon(Icons.camera_alt),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
