import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../models/listing_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/listing_service.dart';
import '../../widgets/mpesa_button.dart';

class ListingDetailScreen extends StatefulWidget {
  final String listingId;

  const ListingDetailScreen({super.key, required this.listingId});

  @override
  State<ListingDetailScreen> createState() => _ListingDetailScreenState();
}

class _ListingDetailScreenState extends State<ListingDetailScreen> {
  final ListingService _listingService = ListingService();
  ListingModel? _listing;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadListing();
  }

  Future<void> _loadListing() async {
    final listing = await _listingService.getListingById(widget.listingId);
    setState(() {
      _listing = listing;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Listing')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_listing == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Listing')),
        body: const Center(child: Text('Listing not found')),
      );
    }

    final listing = _listing!;
    final currentUserId = context.read<AuthProvider>().user?.id;
    final isOwner = listing.userId == currentUserId;

    return Scaffold(
      appBar: AppBar(title: Text(listing.cropType)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Photo
          if (listing.photoUrl != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(
                imageUrl: listing.photoUrl!,
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  height: 200,
                  color: Colors.grey.shade200,
                  child: const Icon(Icons.image, size: 64),
                ),
              ),
            )
          else
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.agriculture, size: 64, color: Colors.grey),
            ),
          const SizedBox(height: 16),
          // Title & Price
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  listing.cropType,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreen,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'KSh ${listing.price.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Details
          _DetailRow(label: 'Category', value: listing.category.toUpperCase()),
          _DetailRow(label: 'Quantity', value: '${listing.quantity} ${listing.unit}'),
          _DetailRow(label: 'Seller', value: listing.sellerName ?? 'Unknown'),
          _DetailRow(label: 'Posted', value: _formatDate(listing.createdAt)),
          const SizedBox(height: 24),
          // Actions
          if (!isOwner) ...[
            MpesaButton(
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.chat, arguments: {
                  'listingId': listing.id,
                  'recipientId': listing.userId,
                });
              },
              label: 'Buy via M-PESA',
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.chat, arguments: {
                  'listingId': listing.id,
                  'recipientId': listing.userId,
                });
              },
              icon: const Icon(Icons.chat),
              label: const Text('Chat with Seller'),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(color: AppTheme.textMuted),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
