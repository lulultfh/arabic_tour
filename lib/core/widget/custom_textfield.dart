import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:arabic_tour/core/theme/colors.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? inputFormatters;
  final int? minLines;
  final int? maxLines;

  /// true = gaya kaca gelap (untuk di atas foto / panel glassmorphism).
  final bool glass;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.prefixIcon,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.inputFormatters,
    this.maxLines = 1,
    this.minLines = 1,
    this.suffixIcon,
    this.glass = false,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(glass ? 16 : 12);
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: color, width: width),
        );

    final errorColor = glass ? const Color(0xFFFFB4A9) : AppColors.error;

    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      inputFormatters: inputFormatters,
      minLines: minLines,
      maxLines: maxLines,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      cursorColor: glass ? AppColors.lightSage : null,
      style: TextStyle(
        color: glass ? AppColors.lightSage : AppColors.lightSage,
        fontSize: 16,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(
          color: glass
              ? AppColors.lightSage.withOpacity(0.78)
              : AppColors.darkOlive,
          fontSize: 15,
        ),
        prefixIcon: prefixIcon != null
            ? Icon(
                prefixIcon,
                color: glass ? AppColors.lightSage : AppColors.darkRed,
              )
            : null,
        suffixIcon: suffixIcon,
        floatingLabelBehavior: FloatingLabelBehavior.never,
        filled: true,
        fillColor: glass
            ? AppColors.landingInk.withOpacity(0.35)
            : AppColors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        errorStyle: TextStyle(
          color: errorColor,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        enabledBorder: border(
          glass ? AppColors.lightSage.withOpacity(0.22) : AppColors.darkOlive,
          1,
        ),
        focusedBorder: border(
          glass ? AppColors.lightSage : AppColors.mediumBrown,
          glass ? 1.5 : 2,
        ),
        errorBorder: border(errorColor, 1),
        focusedErrorBorder: border(errorColor, 2),
      ),
    );
  }
}