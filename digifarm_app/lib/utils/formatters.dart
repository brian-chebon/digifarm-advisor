import 'package:intl/intl.dart';

class Formatters {
  /// Format price in Kenyan Shillings
  static String currency(double amount) {
    final formatter = NumberFormat('#,##0', 'en_US');
    return 'KSh ${formatter.format(amount)}';
  }

  /// Format date as DD/MM/YYYY
  static String date(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  /// Format date as relative time (e.g. "2 hours ago")
  static String timeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);

    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat('dd MMM').format(dateTime);
  }

  /// Format quantity with unit
  static String quantity(double qty, String unit) {
    final formatted = qty == qty.roundToDouble()
        ? qty.round().toString()
        : qty.toStringAsFixed(1);
    return '$formatted $unit';
  }

  /// Format phone number for display
  static String phone(String phone) {
    if (phone.length == 13 && phone.startsWith('+254')) {
      return '+254 ${phone.substring(4, 7)} ${phone.substring(7, 10)} ${phone.substring(10)}';
    }
    return phone;
  }
}
