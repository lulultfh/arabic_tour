import 'package:flutter/services.dart';

class RupiahInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digitsOnly = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    if (digitsOnly.isEmpty) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    final normalized = int.parse(digitsOnly).toString();
    final formatted = CurrencyHelper.formatThousands(normalized);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class CurrencyHelper {
  static String formatThousands(String digits) {
    final clean = digits.replaceAll(RegExp(r'[^0-9]'), '');
    if (clean.isEmpty) return '';

    final buffer = StringBuffer();
    int count = 0;

    for (int i = clean.length - 1; i >= 0; i--) {
      buffer.write(clean[i]);
      count++;
      if (count % 3 == 0 && i != 0) {
        buffer.write('.');
      }
    }

    return buffer.toString().split('').reversed.join();
  }

  static String formatRupiah(double amount) {
    if (amount <= 0) return 'Gratis';
    return 'Rp ${formatThousands(amount.toStringAsFixed(0))}';
  }

  static double parseRupiah(String formattedText) {
    final clean = formattedText.replaceAll(RegExp(r'[^0-9]'), '');
    if (clean.isEmpty) return 0.0;
    return double.tryParse(clean) ?? 0.0;
  }
}