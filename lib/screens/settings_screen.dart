import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:pharmacy_stock_alert/providers/medicine_provider.dart';
import 'package:pharmacy_stock_alert/screens/pharmacy_settings_screen.dart';
import 'package:pharmacy_stock_alert/screens/token_screen.dart';
import 'package:pharmacy_stock_alert/services/pharmacy_service.dart';
import 'package:pharmacy_stock_alert/services/pdf_export_service.dart';
import 'package:share_plus/share_plus.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Notification settings',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            const Text(
                'Background stock and expiry checks run every 15 minutes. You can test notifications below.'),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () async {
                await ref
                    .read(medicineListProvider.notifier)
                    .sendTestNotification();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Test notification sent.')));
                }
              },
              icon: const Icon(Icons.notifications),
              label: const Text('Send test notification'),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const TokenScreen())),
              icon: const Icon(Icons.vpn_key),
              label: const Text('View FCM token'),
            ),
            const SizedBox(height: 24),
            ListTile(
              leading: const Icon(Icons.store),
              title: const Text('Pharmacy Details'),
              subtitle: const Text('Name, address and logo'),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const PharmacySettingsScreen())),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () async {
                // Generate and share PDF with branding
                try {
                  final pharmacyService = PharmacyService.instance;
                  final info = pharmacyService.getInfo();
                  final db = ref.read(medicineListProvider);
                  if (db is AsyncLoading) {
                    if (context.mounted)
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content:
                              Text('Medicines still loading. Try again.')));
                    return;
                  }
                  final medicineList = db.value;
                  if (medicineList == null || medicineList.isEmpty) {
                    if (context.mounted)
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text('No medicines available to export.')));
                    return;
                  }

                  Uint8List? logoBytes;
                  if (info.logoPath != null) {
                    try {
                      final f = File(info.logoPath!);
                      if (await f.exists()) logoBytes = await f.readAsBytes();
                    } catch (_) {
                      logoBytes = null;
                    }
                  } else {
                    // try assets default logo, otherwise fetch a reliable online placeholder
                    try {
                      final bytes = await rootBundle.load('assets/logo.png');
                      logoBytes = bytes.buffer.asUint8List();
                    } catch (_) {
                      // asset missing — attempt network fallback
                      try {
                        const defaultLogoUrl =
                            'https://via.placeholder.com/150.png?text=Pharmacy';
                        final resp = await http.get(Uri.parse(defaultLogoUrl));
                        if (resp.statusCode == 200) {
                          logoBytes = resp.bodyBytes;
                        } else {
                          logoBytes = null;
                        }
                      } catch (_) {
                        logoBytes = null;
                      }
                    }
                  }

                  // show loading dialog
                  if (context.mounted)
                    showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (_) =>
                            const Center(child: CircularProgressIndicator()));

                  final file = await PdfExportService.instance
                      .generateStockReport(medicineList, info.name,
                          info.address, info.phone, logoBytes);

                  if (context.mounted) Navigator.of(context).pop();

                  await SharePlus.instance.share(
                    ShareParams(
                      files: [XFile(file.path)],
                      text: 'Pharmacy stock report',
                    ),
                  );

                  if (context.mounted)
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content:
                            Text('Exported PDF and opened share dialog.')));
                } catch (e) {
                  if (context.mounted) Navigator.of(context).pop();
                  if (context.mounted)
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to export PDF: $e')));
                }
              },
              icon: const Icon(Icons.picture_as_pdf),
              label: const Text('Export Stock Report PDF'),
            ),
            const SizedBox(height: 24),
            const Text('About',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            const Text(
                'Pharmacy Stock Alert monitors inventory levels and expiry dates. Low stock or expiry events generate local alerts.'),
          ],
        ),
      ),
    );
  }
}
