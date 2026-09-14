// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:scan_app/color/text_style.dart';
import 'package:scan_app/utils/History.dart';

class FullscreenHistoryPanel extends StatelessWidget {
  const FullscreenHistoryPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FCF9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        centerTitle: true,
        title: Text(
          'History',
          style: AppTextStyles.subtitle.copyWith(fontSize: 30),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black, size: 30),
          onPressed: () => Navigator.of(context).pop(),
        ),
        elevation: .5,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: HistoryViewerWithDropdown(),
        ),
      ),
    );
  }
}
