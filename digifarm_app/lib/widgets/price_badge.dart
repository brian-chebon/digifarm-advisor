import 'package:flutter/material.dart';

import '../config/theme.dart';

class PriceBadge extends StatelessWidget {
  final double price;
  final String currency;

  const PriceBadge({
    super.key,
    required this.price,
    this.currency = 'KSh',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.primaryGreen.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        '$currency ${price.toStringAsFixed(0)}',
        style: const TextStyle(
          color: AppTheme.primaryGreen,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }
}
