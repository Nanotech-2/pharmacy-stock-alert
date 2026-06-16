import 'package:hive_flutter/hive_flutter.dart';
import '../models/medicine.dart';

class HiveService {
  static const String medicineBoxName = 'medicines';

  Future<void> init() async {
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(MedicineAdapter());
    }

    try {
      await Hive.openBox<Medicine>(medicineBoxName);
    } catch (e) {
      // If the data is incompatible (e.g. missing fields from old version),
      // we wipe the box to allow the app to start.
      await Hive.deleteBoxFromDisk(medicineBoxName);
      await Hive.openBox<Medicine>(medicineBoxName);
    }
  }

  Box<Medicine> getMedicineBox() {
    return Hive.box<Medicine>(medicineBoxName);
  }
}
