// ignore_for_file: file_names, deprecated_member_use

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:scan_app/color/text_style.dart';
import 'package:scan_app/service/helper.dart';

class IngredientAnalysisBox extends StatefulWidget {
  final String userId;
  final String? docId;
  final VoidCallback? onAnalysisComplete;

  const IngredientAnalysisBox({
    super.key,
    required this.userId,
    this.docId,
    this.onAnalysisComplete,
  });

  @override
  State<IngredientAnalysisBox> createState() => _IngredientAnalysisBoxState();
}

class _IngredientAnalysisBoxState extends State<IngredientAnalysisBox> {
  bool _hasTriggered = false;
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _getTargetDocStream(),
      builder: (context, snapshot) {
        final doc = snapshot.data;

        if (!snapshot.hasData || doc == null) {
          return _buildMessage("Waiting for image...");
        }

        if (!doc.exists) {
          return _buildMessage("⚠️ No valid history document found.");
        }

        final data = snapshot.data!.data()!;
        final ingredients = (data['ingredients'] ?? '').toString().trim();
        final cached = (data['analysis'] ?? '').toString().trim();
        final docIdToUse = snapshot.data!.id;

        if (ingredients.isEmpty) {
          return _buildMessage("No ingredients extracted.");
        }

        if (cached.isNotEmpty) {
          _triggerOnce();
          return _AnalysisDisplay(text: cached);
        }

        return FutureBuilder<String>(
          future: analyzeAndCache(
            // ⬅️ Calling extracted helper function
            widget.userId,
            docIdToUse,
            ingredients,
            data['keyword'],
          ),
          builder: (ctx2, fb) {
            if (fb.connectionState != ConnectionState.done) {
              return const Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    CircularProgressIndicator(),
                    Text(
                      '  Processing your request...',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }
            if (fb.hasError || fb.data == null) {
              return _buildMessage(
                "⚠️ Analysis failed. Try again later.\nPull to refresh ↻",
                color: Colors.black,
              );
            }
            final analysisText = fb.data!.trim();

            if (analysisText.isEmpty) {
              return _buildMessage(
                "⚠️ Something went wrong. Check your scan history first,\nthen try re-uploading.",
                color: Colors.black,
              );
            }
            _triggerOnce();
            return _AnalysisDisplay(text: analysisText);
          },
        );
      },
    );
  }

  void _triggerOnce() {
    if (!_hasTriggered && widget.onAnalysisComplete != null) {
      _hasTriggered = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onAnalysisComplete!();
      });
    }
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> _getTargetDocStream() {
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
          .map((snapshot) => snapshot.docs.first);
    }
  }

  Widget _buildMessage(String msg, {Color color = Colors.white}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF14D87A),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        msg,
        style: AppTextStyles.body.copyWith(
          color: color,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _AnalysisDisplay extends StatelessWidget {
  final String text;
  const _AnalysisDisplay({required this.text});

  @override
  Widget build(BuildContext context) {
    final lines = text.trim().split('\n');
    final total = lines.length;
    int good = 0, moderate = 0, harmful = 0;

    List<Widget> chips = lines.map((line) {
      final trimmedLine = line.trim();

      final labelRegex = RegExp(
        r'^(Good|Moderate|Harmful)\s+\|',
        caseSensitive: false,
      );
      final match = labelRegex.firstMatch(trimmedLine);

      String label = '';
      if (match != null) {
        label = match.group(1)!.toLowerCase();
      }

      Color bgColor = Colors.grey.shade300;
      Color textColor = Colors.black;
      String prefix = '';

      switch (label) {
        case 'good':
          good++;
          bgColor = const Color(0xFFAEECCB); // ✅ Light green
          textColor = const Color(0xFF0D1C14);
          prefix = '✅ ';
          break;
        case 'moderate':
          moderate++;
          bgColor = const Color(0xFFFFF3D4); // ⚠️ Light orange
          textColor = const Color(0xFF0D1C14);
          prefix = '⚠️ ';
          break;
        case 'harmful':
          harmful++;
          bgColor = const Color(0xFFFAD5D7); // ❌ Light red
          textColor = const Color(0xFF0D1C14);
          prefix = '❌ ';
          break;
      }

      return Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          prefix + trimmedLine,
          style: AppTextStyles.body.copyWith(
            color: textColor,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }).toList();

    final totalScore = (harmful * 0 + moderate * 1 + good * 2);
    final scoreOutOf = total * 2;
    final percent = scoreOutOf == 0 ? 0.0 : totalScore / scoreOutOf;

    // 🔥 Dynamic bar color logic
    Color barColor;
    if (percent < 0.33) {
      barColor = Colors.red;
    } else if (percent < 0.66) {
      barColor = Colors.orange;
    } else {
      barColor = Colors.green; // green
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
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
          child: Column(children: chips),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Risk Score',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0D1C14),
                    ),
                  ),
                  Text(
                    "${(percent * 10).round()}/10",
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF0D1C14),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              // 🎯 Animated progress bar with color based on score
              LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    children: [
                      Container(
                        height: 8,
                        width: constraints.maxWidth,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD1E8DB),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 600),
                        height: 8,
                        width: constraints.maxWidth * percent,
                        decoration: BoxDecoration(
                          color: barColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}
