/// Form validation. Each validator returns an error message, or null if valid.
class Validators {
  static String? requiredText(String? value, String fieldName) =>
      (value ?? '').trim().isEmpty ? '$fieldName is required' : null;

  static String? barcode(String? value) {
    final missing = requiredText(value, 'Barcode');
    if (missing != null) return missing;
    return RegExp(r'^[A-Za-z0-9-]+$').hasMatch(value!.trim())
        ? null
        : 'Use only letters, digits and hyphens';
  }

  static String? unitPrice(String? value) {
    final missing = requiredText(value, 'Unit price');
    if (missing != null) return missing;
    final number = parseDecimal(value!);
    if (number == null) return 'Enter a valid number';
    return number > 0 ? null : 'Unit price must be greater than 0';
  }

  static String? taxRate(String? value) {
    final missing = requiredText(value, 'Tax rate');
    if (missing != null) return missing;
    final number = int.tryParse(value!.trim());
    if (number == null) return 'Enter a whole number';
    return number >= 0 && number <= 100
        ? null
        : 'Tax rate must be between 0 and 100';
  }

  /// Stock is optional, so an empty value is valid.
  static String? stock(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return null;
    final number = int.tryParse(text);
    if (number == null) return 'Enter a whole number';
    return number >= 0 ? null : 'Stock cannot be negative';
  }

  /// Parses a price written with a dot or a comma. Returns null if invalid.
  static double? parseDecimal(String value) {
    final number = double.tryParse(value.trim().replaceAll(',', '.'));
    return number != null && number.isFinite ? number : null;
  }
}
