import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../models/medicine.dart';
import 'package:pharmacy_stock_alert/providers/medicine_provider.dart';

class AddMedicineScreen extends ConsumerStatefulWidget {
  const AddMedicineScreen({super.key});

  @override
  ConsumerState<AddMedicineScreen> createState() => _AddMedicineScreenState();
}

class _AddMedicineScreenState extends ConsumerState<AddMedicineScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  final _supplierController = TextEditingController();
  final _barcodeController = TextEditingController();
  final _categoryController = TextEditingController();
  final _reorderThresholdController = TextEditingController();
  final _notesController = TextEditingController();
  final _imageUrlController = TextEditingController();
  bool _availableOnline = false;
  final _locationController = TextEditingController();
  final _skuController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _benefitsController = TextEditingController();
  final _dosageFormController = TextEditingController();

  DateTime _expiryDate = DateTime.now().add(const Duration(days: 365));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Add New Medicine',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Image.network(
              'https://images.unsplash.com/photo-1585435557343-3b092031a831?q=80&w=1000&auto=format&fit=crop',
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
              child: Container(color: Colors.white.withValues(alpha: 0.2)),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildVisualHeader(),
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildGlassContainer(
                            child: Column(
                              children: [
                                _buildSectionTitle('Basic Information'),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _nameController,
                                  decoration: _inputDecoration(
                                      'Medicine Name', Icons.medication),
                                  validator: (value) => value!.isEmpty
                                      ? 'Please enter a name'
                                      : null,
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _barcodeController,
                                  decoration: _inputDecoration(
                                      'Barcode / Serial (Optional)',
                                      Icons.qr_code),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildGlassContainer(
                            child: Column(
                              children: [
                                _buildSectionTitle('Inventory Details'),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        controller: _quantityController,
                                        keyboardType: TextInputType.number,
                                        decoration: _inputDecoration(
                                            'Quantity', Icons.inventory),
                                        validator: (value) => (value == null ||
                                                int.tryParse(value) == null)
                                            ? 'Enter valid number'
                                            : null,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: TextFormField(
                                        controller: _priceController,
                                        keyboardType: const TextInputType
                                            .numberWithOptions(decimal: true),
                                        decoration: _inputDecoration(
                                            'Price', Icons.attach_money),
                                        validator: (value) => (value == null ||
                                                double.tryParse(value) == null)
                                            ? 'Enter valid price'
                                            : null,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _categoryController,
                                  decoration: _inputDecoration(
                                      'Category', Icons.category),
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _reorderThresholdController,
                                  keyboardType: TextInputType.number,
                                  decoration: _inputDecoration(
                                      'Reorder Threshold', Icons.alarm),
                                  validator: (value) => (value == null ||
                                          int.tryParse(value) == null)
                                      ? 'Enter threshold'
                                      : null,
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _supplierController,
                                  decoration: _inputDecoration(
                                      'Supplier Name', Icons.business),
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _skuController,
                                  decoration: _inputDecoration(
                                      'SKU / Product Code', Icons.qr_code_2),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildGlassContainer(
                            child: Column(
                              children: [
                                _buildSectionTitle('Product Details'),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _descriptionController,
                                  maxLines: 3,
                                  decoration: _inputDecoration(
                                      'Description (what it is)',
                                      Icons.description),
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _benefitsController,
                                  maxLines: 3,
                                  decoration: _inputDecoration(
                                      'Benefits (why use it)',
                                      Icons.health_and_safety),
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _dosageFormController,
                                  decoration: _inputDecoration(
                                      'Dosage Form (e.g., Syrup, Tablet, Capsule)',
                                      Icons.medication),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildGlassContainer(
                            child: Column(
                              children: [
                                _buildSectionTitle('Expiry Management'),
                                const SizedBox(height: 12),
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.5),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                        color: Colors.white
                                            .withValues(alpha: 0.3)),
                                  ),
                                  child: ListTile(
                                    leading: const Icon(Icons.calendar_today,
                                        color: Colors.teal),
                                    title: const Text('Expiry Date'),
                                    subtitle: Text(
                                      DateFormat('dd MMM yyyy')
                                          .format(_expiryDate),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.teal),
                                    ),
                                    trailing: const Icon(
                                        Icons.arrow_forward_ios,
                                        size: 16),
                                    onTap: () async {
                                      final picked = await showDatePicker(
                                        context: context,
                                        initialDate: _expiryDate,
                                        firstDate: DateTime.now(),
                                        lastDate: DateTime.now()
                                            .add(const Duration(days: 3650)),
                                      );
                                      if (picked != null)
                                        setState(() => _expiryDate = picked);
                                    },
                                  ),
                                ),
                                const SizedBox(height: 16),
                                _buildSectionTitle('Online Tracking'),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _imageUrlController,
                                  decoration: _inputDecoration(
                                      'Image URL', Icons.image),
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _locationController,
                                  decoration: _inputDecoration(
                                      'Storage Location', Icons.location_on),
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _notesController,
                                  maxLines: 3,
                                  decoration: _inputDecoration(
                                      'Notes / Tags', Icons.notes),
                                ),
                                const SizedBox(height: 16),
                                SwitchListTile(
                                  title: const Text('Available Online'),
                                  value: _availableOnline,
                                  activeThumbColor: Colors.teal,
                                  onChanged: (value) =>
                                      setState(() => _availableOnline = value),
                                  secondary: const Icon(
                                      Icons.cloud_done_outlined,
                                      color: Colors.teal),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 40),
                          ElevatedButton(
                            onPressed: _saveMedicine,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15)),
                              elevation: 8,
                              shadowColor: Colors.teal.withValues(alpha: 0.5),
                            ),
                            child: const Text('Save to Inventory',
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisualHeader() {
    return Container(
      height: 160,
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      clipBehavior: Clip.antiAlias,
      decoration:
          BoxDecoration(borderRadius: BorderRadius.circular(30), boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.2),
          blurRadius: 15,
          offset: const Offset(0, 8),
        )
      ]),
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.network(
              'https://images.unsplash.com/photo-1586015555751-63bb77f4322a?q=80&w=1000&auto=format&fit=crop',
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.teal.withValues(alpha: 0.7),
                  ],
                ),
              ),
            ),
          ),
          const Positioned(
            bottom: 20,
            left: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Register New Stock',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(
                            blurRadius: 10,
                            color: Colors.black54,
                            offset: Offset(2, 2))
                      ]),
                ),
                Text(
                  'Keep your inventory accurate',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassContainer({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w900,
          color: Colors.teal[800],
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.teal),
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.5),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.teal.withValues(alpha: 0.1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.teal, width: 2),
      ),
      labelStyle: const TextStyle(color: Colors.teal),
    );
  }

  void _saveMedicine() async {
    if (_formKey.currentState!.validate()) {
      try {
        final medicine = Medicine(
          id: const Uuid().v4(),
          name: _nameController.text.trim(),
          barcode: _barcodeController.text.trim(),
          quantity: int.parse(_quantityController.text),
          price: double.parse(_priceController.text),
          expiryDate: _expiryDate,
          supplier: _supplierController.text.trim(),
          createdAt: DateTime.now(),
          category: _categoryController.text.trim().isEmpty
              ? 'General'
              : _categoryController.text.trim(),
          reorderThreshold: int.tryParse(_reorderThresholdController.text) ?? 5,
          lastRestockDate: DateTime.now(),
          notes: _notesController.text.trim(),
          imageUrl: _imageUrlController.text.trim(),
          availableOnline: _availableOnline,
          location: _locationController.text.trim(),
          description: _descriptionController.text.trim(),
          benefits: _benefitsController.text.trim(),
          dosageForm: _dosageFormController.text.trim().isEmpty
              ? 'Syrup'
              : _dosageFormController.text.trim(),
          sku: _skuController.text.trim(),
        );

        await ref.read(medicineListProvider.notifier).addMedicine(medicine);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Medicine added successfully!'),
              backgroundColor: Colors.teal[700],
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text('Error saving: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }
}
