import 'package:flutter/services.dart';

/// Normalizes Arabic-Indic (`٠-٩`) and Extended Arabic-Indic (`۰-۹`) numerals
/// to ASCII digits (`0-9`) and strips any non-digit characters.
class DigitsOnlyArabicAwareFormatter extends TextInputFormatter {
  const DigitsOnlyArabicAwareFormatter();

  static String normalizeDigits(String input) {
    final buffer = StringBuffer();
    for (final codeUnit in input.codeUnits) {
      if (codeUnit >= 0x30 && codeUnit <= 0x39) {
        // ASCII 0-9
        buffer.writeCharCode(codeUnit);
      } else if (codeUnit >= 0x0660 && codeUnit <= 0x0669) {
        // Arabic-Indic ٠-٩
        buffer.writeCharCode(0x30 + (codeUnit - 0x0660));
      } else if (codeUnit >= 0x06F0 && codeUnit <= 0x06F9) {
        // Extended Arabic-Indic / Persian ۰-۹
        buffer.writeCharCode(0x30 + (codeUnit - 0x06F0));
      }
    }
    return buffer.toString();
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final rawText = newValue.text;
    final filtered = normalizeDigits(rawText);

    if (!newValue.selection.isValid) {
      return TextEditingValue(
        text: filtered,
        selection: TextSelection.collapsed(offset: filtered.length),
      );
    }

    final rawStart = newValue.selection.start.clamp(0, rawText.length);
    final rawEnd = newValue.selection.end.clamp(0, rawText.length);
    final newStart = normalizeDigits(rawText.substring(0, rawStart)).length;
    final newEnd = normalizeDigits(rawText.substring(0, rawEnd)).length;

    return TextEditingValue(
      text: filtered,
      selection: TextSelection(
        baseOffset: newStart.clamp(0, filtered.length),
        extentOffset: newEnd.clamp(0, filtered.length),
      ),
    );
  }
}

/// Validates a teacher phone number: accepts any digits-only phone number
/// of at least 10 digits.
String? validateTeacherPhone(String? value) {
  final normalized = DigitsOnlyArabicAwareFormatter.normalizeDigits(
    (value ?? '').trim(),
  );
  final trimmed = (value ?? '').trim();

  if (trimmed.isEmpty) {
    return 'برجاء إدخال رقم الهاتف';
  }
  if (normalized.length != trimmed.length) {
    return 'رقم الهاتف يجب أن يحتوي على أرقام فقط';
  }
  if (normalized.length < 10) {
    return 'رقم الهاتف يجب أن يكون 10 أرقام على الأقل';
  }
  return null;
}
