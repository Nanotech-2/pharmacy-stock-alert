import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/medicine.dart';

class DatabaseService {
  DatabaseService._internal();
  static final DatabaseService instance = DatabaseService._internal();

  static const String _medicineBoxName = 'medicines';
  late Box<Medicine> _medicineBox;

  Future<void> init() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(MedicineAdapter());
    }

    _medicineBox = await Hive.openBox<Medicine>(_medicineBoxName);
    if (_medicineBox.isEmpty) {
      await _seedSampleData();
    }
  }

  List<Medicine> getAllMedicines() {
    return _medicineBox.values.toList();
  }

  Future<void> addMedicine(Medicine medicine) async {
    await _medicineBox.put(medicine.id, medicine);
  }

  Future<void> updateMedicine(Medicine medicine) async {
    await _medicineBox.put(medicine.id, medicine);
  }

  Future<void> deleteMedicine(String id) async {
    await _medicineBox.delete(id);
  }

  Future<void> deleteAllMedicines() async {
    await _medicineBox.clear();
  }

  Future<void> _seedSampleData() async {
    final now = DateTime.now();
    final sampleMedicines = [
      Medicine(
        id: const Uuid().v4(),
        name: 'Paracetamol 500mg',
        sku: 'PCM-500',
        currentStock: 12,
        reorderThreshold: 10,
        unit: 'tablet',
        expiryDate: now.add(const Duration(days: 120)),
        supplier: 'Metro Pharmacy Hub',
        notes: 'Fast-moving analgesic. Keep in a cool, dry place.',
        lastUpdated: now.subtract(const Duration(days: 2)),
      ),
      Medicine(
        id: const Uuid().v4(),
        name: 'Amoxicillin 250mg',
        sku: 'AMX-250',
        currentStock: 6,
        reorderThreshold: 8,
        unit: 'capsule',
        // For testing: expiring soon in 15 days
        expiryDate: now.add(const Duration(days: 15)),
        supplier: 'Vital Health Supplies',
        notes: 'Expiry approaching. Prioritize sale or donation.',
        lastUpdated: now.subtract(const Duration(days: 3)),
      ),
      Medicine(
        id: const Uuid().v4(),
        name: 'Vitamin C 1000mg',
        sku: 'VTC-1000',
        currentStock: 24,
        reorderThreshold: 12,
        unit: 'tablet',
        expiryDate: now.add(const Duration(days: 340)),
        supplier: 'WellMe Pharma',
        notes: 'Popular immunity supplement.',
        lastUpdated: now.subtract(const Duration(days: 1)),
      ),
      Medicine(
        id: const Uuid().v4(),
        name: 'Zincovit Syrup',
        sku: 'ZVC-200',
        currentStock: 4,
        reorderThreshold: 8,
        unit: 'bottle',
        // For testing: expiring soon in 15 days
        expiryDate: now.add(const Duration(days: 15)),
        supplier: 'NatureCare Pharmaceuticals',
        notes: 'Expiry within 30 days, stock low.',
        lastUpdated: now.subtract(const Duration(days: 4)),
      ),
      Medicine(
        id: const Uuid().v4(),
        name: 'Expired Sample',
        sku: 'EXP-001',
        currentStock: 0,
        reorderThreshold: 5,
        unit: 'tablet',
        // expired 3 days ago for testing
        expiryDate: now.subtract(const Duration(days: 3)),
        supplier: 'Legacy Supplier',
        notes: 'Already expired.',
        lastUpdated: now.subtract(const Duration(days: 10)),
      ),
      Medicine(
        id: const Uuid().v4(),
        name: 'Cough Relief Capsule',
        sku: 'COF-010',
        currentStock: 19,
        reorderThreshold: 15,
        unit: 'capsule',
        expiryDate: now.add(const Duration(days: 90)),
        supplier: 'HealthSource Limited',
        notes: 'Seasonal demand expected.',
        lastUpdated: now.subtract(const Duration(days: 5)),
      ),
    ];

    for (final medicine in sampleMedicines) {
      await _medicineBox.put(medicine.id, medicine);
    }
  }
}
