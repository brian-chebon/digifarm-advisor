import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../config/constants.dart';
import '../../models/listing_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/listings_provider.dart';
import '../../widgets/crop_dropdown.dart';

class NewListingScreen extends StatefulWidget {
  const NewListingScreen({super.key});

  @override
  State<NewListingScreen> createState() => _NewListingScreenState();
}

class _NewListingScreenState extends State<NewListingScreen> {
  final _formKey = GlobalKey<FormState>();
  String _category = ListingCategory.produce;
  String? _cropType;
  final _qtyController = TextEditingController();
  final _priceController = TextEditingController();
  String _unit = 'kg';
  Uint8List? _photoBytes;

  @override
  void dispose() {
    _qtyController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final listingsProvider = context.watch<ListingsProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Post New Listing')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Category
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: const [
                DropdownMenuItem(value: 'produce', child: Text('Produce')),
                DropdownMenuItem(value: 'input', child: Text('Input')),
              ],
              onChanged: (val) {
                if (val != null) setState(() => _category = val);
              },
            ),
            const SizedBox(height: 16),
            // Crop type
            CropDropdown(
              value: _cropType,
              onChanged: (val) => setState(() => _cropType = val),
              isRequired: true,
            ),
            const SizedBox(height: 16),
            // Quantity
            TextFormField(
              controller: _qtyController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Quantity'),
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Enter quantity' : null,
            ),
            const SizedBox(height: 16),
            // Unit
            DropdownButtonFormField<String>(
              initialValue: _unit,
              decoration: const InputDecoration(labelText: 'Unit'),
              items: Units.all
                  .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _unit = val);
              },
            ),
            const SizedBox(height: 16),
            // Price
            TextFormField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Price (KSh)',
                prefixText: 'KSh ',
              ),
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Enter price' : null,
            ),
            const SizedBox(height: 16),
            // Photo
            OutlinedButton.icon(
              onPressed: _pickPhoto,
              icon: const Icon(Icons.camera_alt),
              label: Text(_photoBytes != null ? 'Photo selected' : 'Add Photo'),
            ),
            if (_photoBytes != null) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.memory(_photoBytes!, height: 150, fit: BoxFit.cover),
              ),
            ],
            const SizedBox(height: 32),
            // Submit
            ElevatedButton(
              onPressed: listingsProvider.isLoading ? null : _submitListing,
              child: listingsProvider.isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Post to Market'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 800,
      imageQuality: 80,
    );
    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() => _photoBytes = bytes);
    }
  }

  Future<void> _submitListing() async {
    if (!_formKey.currentState!.validate() || _cropType == null) return;

    final userId = context.read<AuthProvider>().user!.id;

    final listing = ListingModel(
      id: '',
      userId: userId,
      category: _category,
      cropType: _cropType!,
      quantity: double.parse(_qtyController.text),
      price: double.parse(_priceController.text),
      unit: _unit,
      status: 'active',
      createdAt: DateTime.now(),
    );

    final created = await context.read<ListingsProvider>().createListing(
          listing,
          photoBytes: _photoBytes,
        );

    if (created != null && mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Listing posted successfully!')),
      );
    }
  }
}
