import 'package:flutter/material.dart';

import '../config/theme.dart';

class MpesaButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String label;
  final bool compact;

  const MpesaButton({
    super.key,
    required this.onPressed,
    this.label = 'Pay with M-PESA',
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: Colors.white,
          backgroundColor: AppTheme.mpesaGreen,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        ),
        child: Text(label, style: const TextStyle(fontSize: 13)),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.payment),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.mpesaGreen,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
