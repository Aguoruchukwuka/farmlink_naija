// lib/features/auth/screens/create_listing_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/listing_provider.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/crop_selector_grid.dart';

class CreateListingScreen extends StatefulWidget {
  const CreateListingScreen({super.key});

  @override
  State<CreateListingScreen> createState() => _CreateListingScreenState();
}

class _CreateListingScreenState extends State<CreateListingScreen> {
  Crop? _selectedCrop;
  final _quantityCtrl    = TextEditingController();
  final _priceCtrl       = TextEditingController();
  final _locationCtrl    = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _quantityCtrl.dispose();
    _priceCtrl.dispose();
    _locationCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_selectedCrop == null) {
      _showSnack('Please select a crop.');
      return;
    }
    final qty   = double.tryParse(_quantityCtrl.text.trim());
    final price = double.tryParse(_priceCtrl.text.trim());
    if (qty == null || qty <= 0) {
      _showSnack('Enter a valid quantity.');
      return;
    }
    if (price == null || price <= 0) {
      _showSnack('Enter a valid price per kg.');
      return;
    }
    if (_locationCtrl.text.trim().isEmpty) {
      _showSnack('Please enter your location.');
      return;
    }

    setState(() => _isSubmitting = true);

    final user = context.read<AuthProvider>().currentUser!;
    final listing = ListingModel(
      id:          const Uuid().v4(),
      farmerId:    user.id,
      farmerName:  user.fullName,
      farmerState: user.state,
      crop:        _selectedCrop!,
      quantityKg:  qty,
      pricePerKg:  price,
      location:    _locationCtrl.text.trim(),
      description: _descriptionCtrl.text.trim().isNotEmpty
          ? _descriptionCtrl.text.trim()
          : null,
      createdAt:  DateTime.now(),
      expiryDate: DateTime.now().add(const Duration(days: 30)),
    );

    final ok = await context.read<ListingProvider>().addListing(listing);

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Listing posted successfully!')),
      );
      // Pop back to wherever we came from (usually My Listings or Dashboard)
      Navigator.pop(context, true);
    } else {
      _showSnack(context.read<ListingProvider>().errorMessage ??
          'Failed to post listing. Please try again.');
    }
  }

  void _showSnack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Listing'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Select Crop',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 12),
            CropSelectorGrid(
              selectedCrop: _selectedCrop,
              onCropSelected: (crop) => setState(() => _selectedCrop = crop),
            ),
            const SizedBox(height: 24),
            AppTextField(
              controller: _quantityCtrl,
              label: 'Quantity (kg)',
              hint: 'e.g. 100',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _priceCtrl,
              label: 'Price per kg (₦)',
              hint: 'e.g. 250',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _locationCtrl,
              label: 'Location',
              hint: 'e.g. Kano Central Market',
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _descriptionCtrl,
              label: 'Description (optional)',
              hint: 'Any additional details about your produce...',
              maxLines: 3,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: AppButton(
                text: 'Post Listing',
                isLoading: _isSubmitting,
                onPressed: _isSubmitting ? null : _submit,
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
