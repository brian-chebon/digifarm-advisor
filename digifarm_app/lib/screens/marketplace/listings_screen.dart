import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/routes.dart';
import '../../providers/listings_provider.dart';
import '../../widgets/listing_tile.dart';
import '../../widgets/crop_dropdown.dart';
import '../../widgets/offline_banner.dart';

class ListingsScreen extends StatefulWidget {
  const ListingsScreen({super.key});

  @override
  State<ListingsScreen> createState() => _ListingsScreenState();
}

class _ListingsScreenState extends State<ListingsScreen> {
  String? _selectedCategory;
  String? _selectedCrop;

  @override
  void initState() {
    super.initState();
    context.read<ListingsProvider>().fetchListings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Marketplace'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.newListing),
          ),
        ],
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          // Filters
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedCategory,
                    hint: const Text('Category'),
                    isExpanded: true,
                    items: const [
                      DropdownMenuItem(value: null, child: Text('All')),
                      DropdownMenuItem(value: 'produce', child: Text('Produce')),
                      DropdownMenuItem(value: 'input', child: Text('Inputs')),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedCategory = val);
                      _applyFilters();
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CropDropdown(
                    value: _selectedCrop,
                    onChanged: (val) {
                      setState(() => _selectedCrop = val);
                      _applyFilters();
                    },
                  ),
                ),
              ],
            ),
          ),
          // Listings
          Expanded(
            child: Consumer<ListingsProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                final listings = provider.listings;
                if (listings.isEmpty) {
                  return const Center(child: Text('No listings available'));
                }

                return RefreshIndicator(
                  onRefresh: () async => _applyFilters(),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: listings.length,
                    itemBuilder: (context, index) {
                      return ListingTile(
                        listing: listings[index],
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.listingDetail,
                          arguments: listings[index].id,
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _applyFilters() {
    context.read<ListingsProvider>().fetchListings(
          category: _selectedCategory,
          cropType: _selectedCrop,
        );
  }
}
