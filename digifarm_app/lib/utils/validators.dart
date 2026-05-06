class Validators {
  /// Validate Kenyan phone number (+254...)
  static String? phone(String? value) {
    if (value == null || value.isEmpty) return 'Phone number is required';
    final cleaned = value.replaceAll(RegExp(r'\s+'), '');
    if (!RegExp(r'^\+254[17]\d{8}$').hasMatch(cleaned)) {
      return 'Enter a valid Kenyan phone number (+254...)';
    }
    return null;
  }

  /// Validate price
  static String? price(String? value) {
    if (value == null || value.isEmpty) return 'Price is required';
    final parsed = double.tryParse(value);
    if (parsed == null || parsed <= 0) return 'Enter a valid price';
    return null;
  }

  /// Validate quantity
  static String? quantity(String? value) {
    if (value == null || value.isEmpty) return 'Quantity is required';
    final parsed = double.tryParse(value);
    if (parsed == null || parsed <= 0) return 'Enter a valid quantity';
    return null;
  }

  /// Validate required field
  static String? required(String? value, [String fieldName = 'This field']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  /// Validate OTP (6 digits)
  static String? otp(String? value) {
    if (value == null || value.isEmpty) return 'OTP is required';
    if (!RegExp(r'^\d{6}$').hasMatch(value)) return 'Enter a 6-digit code';
    return null;
  }
}
