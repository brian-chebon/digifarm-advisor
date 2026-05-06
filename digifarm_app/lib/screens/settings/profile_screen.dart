import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../config/constants.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _villageController;
  late String _county;
  late List<String> _crops;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user!;
    _nameController = TextEditingController(text: user.name);
    _villageController = TextEditingController(text: user.village);
    _county = user.county;
    _crops = List.from(user.crops);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _villageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user!;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            // Avatar
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: AppTheme.primaryGreen,
                    child: Text(
                      user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                      style: const TextStyle(fontSize: 36, color: Colors.white),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.white,
                      child: IconButton(
                        icon: const Icon(Icons.camera_alt, size: 18),
                        onPressed: () {
                          // TODO: Upload profile photo
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                user.phone,
                style: const TextStyle(color: AppTheme.textMuted),
              ),
            ),
            // KYC badge
            if (user.kycStatus == 'verified')
              Center(
                child: Chip(
                  avatar: const Icon(Icons.verified, color: Colors.green, size: 18),
                  label: const Text('Verified Farmer'),
                  backgroundColor: Colors.green.shade50,
                ),
              ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _villageController,
              decoration: const InputDecoration(labelText: 'Village / Town'),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _county.isNotEmpty ? _county : null,
              decoration: const InputDecoration(labelText: 'County'),
              items: [
                'Nakuru', 'Kiambu', 'Uasin Gishu', 'Trans Nzoia', 'Kakamega',
                'Bungoma', 'Nandi', 'Kisumu', 'Nyeri', 'Meru',
              ].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _county = val);
              },
            ),
            const SizedBox(height: 24),
            Text('Crops Grown', style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: CropTypes.all.map((crop) {
                final selected = _crops.contains(crop);
                return FilterChip(
                  label: Text(crop),
                  selected: selected,
                  onSelected: (val) {
                    setState(() {
                      val ? _crops.add(crop) : _crops.remove(crop);
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            // KYC upload
            if (user.kycStatus != 'verified')
              OutlinedButton.icon(
                onPressed: _uploadKyc,
                icon: const Icon(Icons.badge),
                label: const Text('Upload ID for Verification'),
              ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: authProvider.isLoading ? null : _saveProfile,
              child: const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final user = context.read<AuthProvider>().user!.copyWith(
          name: _nameController.text.trim(),
          village: _villageController.text.trim(),
          county: _county,
          crops: _crops,
        );
    await context.read<AuthProvider>().updateProfile(user);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated')),
      );
    }
  }

  Future<void> _uploadKyc() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      // TODO: Upload KYC image, update kyc_status to 'pending'
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ID uploaded for review')),
        );
      }
    }
  }
}
