import 'package:arabic_tour/core/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData? prefixIcon;
  final String? prefixText;
  final Widget? suffixIcon;
  final bool obscureText;
  final bool readOnly;
  final VoidCallback? onTap;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? inputFormatters;
  final int? minLines;
  final int? maxLines;
  final Color borderColor;
  final bool glass;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.prefixIcon,
    this.prefixText,
    this.suffixIcon,
    this.obscureText = false,
    this.readOnly = false,
    this.onTap,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.inputFormatters,
    this.minLines = 1,
    this.maxLines = 1,
    this.borderColor = AppColors.forestGreen,
    this.glass = false,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(glass ? 16 : 12);

    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: color, width: width),
        );

    final errorColor = glass ? AppColors.lightError : AppColors.error;

    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      readOnly: readOnly,
      onTap: onTap,
      keyboardType: keyboardType,
      validator: validator,
      inputFormatters: inputFormatters,
      minLines: minLines,
      maxLines: maxLines,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      cursorColor: glass ? AppColors.lightSage : null,
      style: TextStyle(
        color: glass ? AppColors.lightSage : AppColors.landingInk,
        fontSize: glass ? 16 : 15,
        fontWeight: glass ? FontWeight.normal : FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(
          color: glass
              ? AppColors.lightSage.withOpacity(0.78)
              : AppColors.mutedText.withOpacity(0.55),
          fontSize: glass ? 15 : 14,
          fontWeight: FontWeight.normal,
        ),
        prefixIcon: prefixIcon != null
            ? Icon(
                prefixIcon,
                color: glass ? AppColors.lightSage : AppColors.forestGreen,
                size: glass ? 22 : 20,
              )
            : null,
        prefixText: prefixText,
        prefixStyle: TextStyle(
          color: glass ? AppColors.lightSage : AppColors.landingInk,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        suffixIcon: suffixIcon,
        floatingLabelBehavior: FloatingLabelBehavior.never,
        filled: true,
        fillColor: glass
            ? AppColors.landingInk.withOpacity(0.35)
            : AppColors.white,
        contentPadding: EdgeInsets.symmetric(
          vertical: glass ? 16 : 15,
          horizontal: glass ? 20 : 18,
        ),
        errorStyle: TextStyle(
          color: errorColor,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        enabledBorder: border(
          glass ? AppColors.lightSage.withOpacity(0.22) : borderColor,
          1,
        ),
        focusedBorder: border(
          glass ? AppColors.lightSage : AppColors.forestGreen,
          glass ? 1.5 : 1.8,
        ),
        errorBorder: border(errorColor, 1),
        focusedErrorBorder: border(errorColor, glass ? 2 : 1.8),
      ),
    );
  }
}