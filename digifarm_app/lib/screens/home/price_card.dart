import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../providers/prices_provider.dart';
import '../../widgets/price_badge.dart';

class PriceCard extends StatelessWidget {
  const PriceCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PricesProvider>(
      builder: (context, pricesProvider, _) {
        final prices = pricesProvider.prices;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Market Prices',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontSize: 18,
                          ),
                    ),
                    if (pricesProvider.lastUpdated != null)
                      Text(
                        'Updated',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppTheme.textMuted),
                      ),
                  ],
                ),
                const Divider(),
                if (pricesProvider.isLoading)
                  const Center(child: CircularProgressIndicator())
                else if (prices.isEmpty)
                  const Text('No price data available')
                else
                  ...prices.take(5).map(
                    (price) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            price.cropType,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          PriceBadge(price: price.price),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
