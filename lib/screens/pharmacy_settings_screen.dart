// Removed unused imports: no direct File/Uint8List use in this screen.

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_stock_alert/models/pharmacy_info.dart';
import 'package:pharmacy_stock_alert/services/pharmacy_service.dart';

class PharmacySettingsScreen extends ConsumerStatefulWidget {
  const PharmacySettingsScreen({super.key});

  @override
  ConsumerState<PharmacySettingsScreen> createState() =>
      _PharmacySettingsScreenState();
}

class _PharmacySettingsScreenState
    extends ConsumerState<PharmacySettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  String? _logoPath;

  @override
  void initState() {
    super.initState();
    final info = PharmacyService.instance.getInfo();
    _nameController.text = info.name;
    _addressController.text = info.address;
    _phoneController.text = info.phone;
    _logoPath = info.logoPath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickLogo() async {
    final result = await FilePicker.platform
        .pickFiles(type: FileType.image, withData: true);
    if (result == null) return;
    final bytes = result.files.single.bytes;
    if (bytes == null) return;
    final path = await PharmacyService.instance.saveLogoFromBytes(bytes);
    setState(() {
      _logoPath = path;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final info = PharmacyInfo(
        name: _nameController.text,
        address: _addressController.text,
        phone: _phoneController.text,
        logoPath: _logoPath);
    await PharmacyService.instance.saveInfo(info);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pharmacy Details')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Pharmacy name'),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Enter name' : null),
              const SizedBox(height: 12),
              TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(labelText: 'Address'),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Enter address' : null),
              const SizedBox(height: 12),
              TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(labelText: 'Phone'),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Enter phone' : null),
              const SizedBox(height: 12),
              Row(children: [
                ElevatedButton.icon(
                    onPressed: _pickLogo,
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Upload Logo')),
                const SizedBox(width: 12),
                if (_logoPath != null)
                  Expanded(
                      child: Text('Logo: $_logoPath',
                          overflow: TextOverflow.ellipsis)),
              ]),
              const Spacer(),
              ElevatedButton(onPressed: _save, child: const Text('Save')),
            ],
          ),
        ),
      ),
    );
  }
}
