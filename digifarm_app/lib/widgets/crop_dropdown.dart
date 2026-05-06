import 'package:flutter/material.dart';

import '../config/constants.dart';

class CropDropdown extends StatelessWidget {
  final String? value;
  final ValueChanged<String?> onChanged;
  final bool isRequired;

  const CropDropdown({
    super.key,
    this.value,
    required this.onChanged,
    this.isRequired = false,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: const InputDecoration(labelText: 'Crop Type'),
      hint: const Text('Select crop'),
      isExpanded: true,
      items: [
        if (!isRequired)
          const DropdownMenuItem<String>(value: null, child: Text('All Crops')),
        ...CropTypes.all.map(
          (crop) => DropdownMenuItem(value: crop, child: Text(crop)),
        ),
      ],
      onChanged: onChanged,
      validator: isRequired
          ? (v) => v == null ? 'Please select a crop type' : null
          : null,
    );
  }
}
