import 'dart:io';
import 'dart:typed_data';

import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pharmacy_stock_alert/models/pharmacy_info.dart';

class PharmacyService {
  PharmacyService._();
  static final instance = PharmacyService._();

  static const String _boxName = 'pharmacy_info';
  late Box _box;

  Future<void> init() async {
    if (!Hive.isAdapterRegistered(5)) {
      Hive.registerAdapter(PharmacyInfoAdapter());
    }
    _box = await Hive.openBox(_boxName);
    if (_box.isEmpty) {
      // seed default
      final defaultInfo = PharmacyInfo(
        name: 'My Pharmacy',
        address: 'Accra, Greater Accra Region, GH',
        phone: '+233 XXX',
        logoPath: null,
      );
      await saveInfo(defaultInfo);
    }
  }

  PharmacyInfo getInfo() {
    final map = _box.get('info') as PharmacyInfo?;
    if (map == null) {
      return PharmacyInfo(
          name: 'My Pharmacy',
          address: 'Accra, Greater Accra Region, GH',
          phone: '+233 XXX');
    }
    return map;
  }

  Future<void> saveInfo(PharmacyInfo info) async {
    await _box.put('info', info);
  }

  Future<String> saveLogoFromBytes(Uint8List bytes) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(
        '${dir.path}/pharmacy_logo_${DateTime.now().toIso8601String()}.png');
    await file.writeAsBytes(bytes);
    final info = getInfo();
    final updated = PharmacyInfo(
        name: info.name,
        address: info.address,
        phone: info.phone,
        logoPath: file.path);
    await saveInfo(updated);
    return file.path;
  }
}
