import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/constants.dart';
import '../../config/routes.dart';
import '../../providers/auth_provider.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _villageController = TextEditingController();
  String _selectedCounty = Defaults.defaultCounty;
  final List<String> _selectedCrops = [];

  final List<String> _counties = [
    'Nakuru', 'Kiambu', 'Uasin Gishu', 'Trans Nzoia', 'Kakamega',
    'Bungoma', 'Nandi', 'Kisumu', 'Nyeri', 'Meru', 'Machakos',
    'Murang\'a', 'Laikipia', 'Nyandarua', 'Bomet', 'Kericho',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _villageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Setup Profile')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'Tell us about yourself',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Your Name',
                prefixIcon: Icon(Icons.person),
              ),
              validator: (v) => (v == null || v.isEmpty) ? 'Please enter your name' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _villageController,
              decoration: const InputDecoration(
                labelText: 'Village / Town',
                prefixIcon: Icon(Icons.location_on),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _selectedCounty,
              decoration: const InputDecoration(
                labelText: 'County',
                prefixIcon: Icon(Icons.map),
              ),
              items: _counties
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedCounty = val);
              },
            ),
            const SizedBox(height: 24),
            Text(
              'What crops do you grow?',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: CropTypes.all.map((crop) {
                final selected = _selectedCrops.contains(crop);
                return FilterChip(
                  label: Text(crop),
                  selected: selected,
                  onSelected: (val) {
                    setState(() {
                      if (val) {
                        _selectedCrops.add(crop);
                      } else {
                        _selectedCrops.remove(crop);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: authProvider.isLoading
                  ? null
                  : () async {
                      if (_formKey.currentState!.validate()) {
                        final user = authProvider.user!.copyWith(
                          name: _nameController.text.trim(),
                          village: _villageController.text.trim(),
                          county: _selectedCounty,
                          crops: _selectedCrops,
                        );
                        await authProvider.updateProfile(user);
                        if (!context.mounted) return;
                        Navigator.pushReplacementNamed(context, AppRoutes.home);
                      }
                    },
              child: const Text('Save & Continue'),
            ),
          ],
        ),
      ),
    );
  }
}
