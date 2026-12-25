import 'package:flutter/material.dart';
import '../app_theme.dart';

OutlineInputBorder _border(Color color, [double width = 1]) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: color, width: width),
  );
}


class LabeledField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final bool obscure;
  final TextInputType keyboardType;

  const LabeledField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.obscure = false,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.darkGreen,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          style: const TextStyle(color: AppColors.darkGreen),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF4F8A4B)),
            filled: true,
            fillColor: const Color(0xFFFDFBF3),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            border: _border(const Color(0xFFE6E1CC)),
            enabledBorder: _border(const Color(0xFFE6E1CC)),
            focusedBorder: _border(AppColors.darkGreen, 1.5),
          ),
        ),
      ],
    );
  }
}