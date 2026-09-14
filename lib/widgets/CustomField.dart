// ignore_for_file: file_names, use_super_parameters

import 'package:flutter/material.dart';

class CustomTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final bool showCursor;
  final TextInputType keyboardType;
  final bool isPassword;
  final FormFieldValidator<String>? validator;
  final FormFieldSetter<String>? onSaved;
  final bool enabled;
  final bool autoFocus;

  const CustomTextField({
    Key? key,
    required this.controller,
    required this.hintText,
    this.showCursor = true,
    this.keyboardType = TextInputType.text,
    this.isPassword = false,
    this.validator,
    this.onSaved,
    this.enabled = true,
    this.autoFocus = false,
  }) : super(key: key);

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _obscureText = false;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.isPassword;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F2ED), // Light greenish input background
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      height: 56,
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          Expanded(
            child: TextFormField(
              controller: widget.controller,
              validator: widget.validator,
              onSaved: widget.onSaved,
              keyboardType: widget.keyboardType,
              obscureText: _obscureText,
              showCursor: widget.showCursor,
              cursorColor: Colors.black,
              autofocus: widget.autoFocus,
              enabled: widget.enabled,
              style: const TextStyle(
                color: Color(0xFF0C1C14), // Dark green text
                fontSize: 16,
              ),
              decoration: InputDecoration(
                hintText: widget.hintText,
                hintStyle: const TextStyle(
                  color: Color(0xFF14D87A), // Muted blue hint
                ),
                border: InputBorder.none,
                isCollapsed: true,
              ),
            ),
          ),
          if (widget.isPassword)
            IconButton(
              icon: Icon(
                _obscureText ? Icons.visibility_off : Icons.visibility,
                color: Colors.black,
              ),
              onPressed: () => setState(() {
                _obscureText = !_obscureText;
              }),
            ),
        ],
      ),
    );
  }
}
