// ignore_for_file: use_build_context_synchronously, deprecated_member_use

import 'dart:convert';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:scan_app/service/Drawer.dart';
// import 'package:scan_app/test/banner_ads.dart';
import '../color/text_style.dart';
import '../service/Ingredients.dart';
import '../test/extra.dart';
import '../utils/preview.dart';
import '../utils/Image.dart';
import '../utils/camera.dart';
import '../utils/google_wid.dart';
import '../widgets/Snackbar.dart';
import 'login.dart';

class HomeScreen extends StatefulWidget {
  final User user;

  const HomeScreen({super.key, required this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  String? firestoreDisplayName;
  String? firestorePhotoUrl;
  bool _showDisclaimer = false;

  late AnimationController _flickerController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _loadFirestoreDisplayName();

    _flickerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fadeAnimation =
        Tween<double>(begin: 0.3, end: 1.0).animate(
          CurvedAnimation(parent: _flickerController, curve: Curves.easeInOut),
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            _flickerController.reverse();
          } else if (status == AnimationStatus.dismissed) {
            _flickerController.forward();
          }
        });
  }

  void _triggerDisclaimer() {
    if (!_showDisclaimer) {
      setState(() => _showDisclaimer = true);
      _flickerController.forward(); // Start flicker

      Future.delayed(const Duration(seconds: 10), () {
        if (mounted) {
          _flickerController.stop();
          setState(() => _showDisclaimer = false);
        }
      });
    }
  }

  Future<void> _loadFirestoreDisplayName() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.user.uid)
          .get();
      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        setState(() {
          firestoreDisplayName = data['displayName'];
          firestorePhotoUrl = data['photoURL'];
        });
      }
    } catch (e) {
      debugPrint('Error fetching displayName or photoURL from Firestore: $e');
    }
  }

  void _openHistoryPanel() {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: true,
        pageBuilder: (_, __, ___) => const FullscreenHistoryPanel(),
        transitionsBuilder: (_, animation, __, child) {
          return SlideTransition(
            position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                .animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                ),
            child: child,
          );
        },
      ),
    );
  }

  Future<void> updateUserProfilePicture({
    required BuildContext context,
    required String userId,
  }) async {
    try {
      final pickedImage = await ImagePicker().pickImage(
        source: ImageSource.gallery,
      );
      if (pickedImage != null) {
        final bytes = await pickedImage.readAsBytes();
        final base64Image = base64Encode(bytes);
        // 👇 Update Firestore user's `photoURL` with base64 string
        await FirebaseFirestore.instance.collection('users').doc(userId).update(
          {'photoURL': base64Image},
        );
        showCustomSnackBar(context, '✅ Profile picture updated');
      } else {
        showCustomSnackBar(context, '❌ No image selected', isError: true);
      }
    } catch (e) {
      debugPrint('Profile picture update error: $e');
      showCustomSnackBar(
        context,
        '❌ Failed to update profile picture',
        isError: true,
      );
    }
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Confirm Logout"),
          content: const Text("Are you sure you want to logout?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ButtonStyle(
                backgroundColor: MaterialStateProperty.all(
                  const Color(0xFF14D87A), // Your theme green
                ),
              ),
              onPressed: () async {
                await GoogleSignInService.signOut(); // Perform sign out
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => LoginScreen()),
                  (route) => false,
                );
              },
              child: const Text("Logout", style: AppTextStyles.label),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FCF9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: AnimatedTextKit(
          isRepeatingAnimation: false,
          animatedTexts: [
            TypewriterAnimatedText(
              'ScanSafe.AI',
              textStyle: AppTextStyles.title,
              speed: const Duration(milliseconds: 120),
            ),
          ],
        ),
        centerTitle: true,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.black, size: 30),
          tooltip: "Open History",
          onPressed: _openHistoryPanel,
        ),
        actions: [
          IconButton(
            onPressed: () {
              _showLogoutDialog(context);
            },
            icon: const Icon(Icons.exit_to_app, color: Colors.black, size: 30),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: const Color(0xFF14D87A),
          onRefresh: () async {
            await _loadFirestoreDisplayName();
            setState(() {});
          },
          child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(widget.user.uid)
                .snapshots(),
            builder: (ctx, snapshot) {
              if (!snapshot.hasData || !snapshot.data!.exists) {
                return const Center(child: CircularProgressIndicator());
              }

              final data = snapshot.data!.data()!;
              final displayName =
                  data['displayName'] ?? widget.user.displayName ?? 'User';
              final photoURL = data['photoURL'];

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Column(
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              GestureDetector(
                                onTap: () async {
                                  await updateUserProfilePicture(
                                    context: context,
                                    userId: widget.user.uid,
                                  );
                                },
                                child: CircleAvatar(
                                  radius: 53,
                                  backgroundColor: Colors.grey[300],
                                  child: ClipOval(
                                    child: SizedBox(
                                      width: 100,
                                      height: 100,
                                      child:
                                          (photoURL != null &&
                                              photoURL.isNotEmpty)
                                          ? (photoURL.startsWith('http')
                                                ? Image.network(
                                                    photoURL,
                                                    fit: BoxFit.cover,
                                                  )
                                                : Image.memory(
                                                    base64Decode(photoURL),
                                                    fit: BoxFit.fill,
                                                  ))
                                          : Image.asset(
                                              'assets/profile.jpg',
                                              fit: BoxFit.cover,
                                            ),
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                right: -25,
                                bottom: -25,
                                child: SizedBox(
                                  width: 60,
                                  height: 60,
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(30),
                                      onTap: () async {
                                        await updateUserProfilePicture(
                                          context: context,
                                          userId: widget.user.uid,
                                        );
                                      },
                                      child: const Center(
                                        child: Icon(
                                          Icons.add_a_photo_outlined,
                                          color: Colors.black,
                                          size: 22,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 25),
                          Text(
                            'Welcome, $displayName',
                            style: AppTextStyles.subtitle,
                          ),
                          Text(
                            widget.user.email ?? '',
                            style: AppTextStyles.inputHint,
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                    Center(
                      child: ScanButton(
                        ontap: () async {
                          if (widget.user.uid.isNotEmpty) {
                            try {
                              final cameras = await availableCameras();
                              final camera = cameras.first;
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => CameraPreviewScreen(
                                    camera: camera,
                                    documentId: widget.user.uid,
                                    userId: widget.user.uid,
                                  ),
                                ),
                              );
                            } catch (e) {
                              debugPrint('Camera error: $e');
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('❌ Failed to open camera'),
                                ),
                              );
                            }
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('⚠️ No valid user ID found'),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: UploadButton(
                        ontap: () {
                          performImageActionsBase64(
                            context,
                            widget.user.uid,
                            widget.user.uid,
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text('OCR Output', style: AppTextStyles.subtitle),
                    const SizedBox(height: 12),
                    OcrOutputBox(userId: widget.user.uid),
                    const SizedBox(height: 20),
                    Text('Ingredient Analysis', style: AppTextStyles.subtitle),
                    const SizedBox(height: 12),
                    IngredientAnalysisBox(
                      userId: widget.user.uid,
                      onAnalysisComplete: _triggerDisclaimer,
                    ),
                    const SizedBox(height: 25),

                    // Show disclaimer when active, otherwise show the ad
                    if (_showDisclaimer)
                      Center(
                        child: FadeTransition(
                          opacity: _fadeAnimation,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Text(
                              "🤖 AI analysis — not always 100% accurate. ℹ️ Use with caution.",
                              style: AppTextStyles.inputHint.copyWith(
                                fontSize: 13,
                                color: Colors.black54,
                                fontStyle: FontStyle.italic,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      )
                    else
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.only(top: 12),
                          // child: MyBannerAdWidget(),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
