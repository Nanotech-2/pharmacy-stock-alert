import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/medicine.dart';
import '../models/online_stock_status.dart';
import '../services/hive_service.dart';
import '../services/online_service.dart';
import '../services/ai_service.dart';

class StockProvider with ChangeNotifier {
  final HiveService _hiveService;
  final OnlineService _onlineService;
  final AIService _aiService;

  List<Medicine> _medicines = [];
  List<OnlineStockStatus> _onlineStatuses = [];
  bool _hasCheckedAlerts = false;
  bool _isOnlineLoading = false;
  bool _isLoading = true;

  List<Medicine> get medicines => _medicines;
  List<OnlineStockStatus> get onlineStatuses => _onlineStatuses;
  bool get isOnlineLoading => _isOnlineLoading;
  bool get isLoading => _isLoading;

  List<Medicine> get lowStockMedicines =>
      _medicines.where((m) => m.isLowStock).toList();

  List<Medicine> get expiringSoonMedicines {
    final now = DateTime.now();
    final thirtyDaysFromNow = now.add(const Duration(days: 30));
    return _medicines
        .where((m) => m.expiryDate.isBefore(thirtyDaysFromNow))
        .toList();
  }

  List<Medicine> get reorderNeeded =>
      _medicines.where((m) => m.needsReorder).toList();

  int get alertCount {
    if (_hasCheckedAlerts) return 0;
    return lowStockMedicines.length + expiringSoonMedicines.length;
  }

  int get onlineAvailableCount =>
      _medicines.where((m) => m.availableOnline).length;

  Set<String> get categories => _medicines.map((m) => m.category).toSet();

  StockProvider(
      {HiveService? hiveService,
      OnlineService? onlineService,
      AIService? aiService})
      : _hiveService = hiveService ?? HiveService(),
        _onlineService = onlineService ?? OnlineService(),
        _aiService = aiService ?? const AIService() {
    _loadMedicines();
  }

  Future<void> refresh() async {
    await _loadMedicines();
  }

  void markAlertsAsRead() {
    _hasCheckedAlerts = true;
    notifyListeners();
  }

  Future<void> fetchOnlineStockStatus() async {
    _isOnlineLoading = true;
    notifyListeners();
    try {
      _onlineStatuses = await _onlineService.fetchOnlineStockStatus(_medicines);
    } catch (e) {
      debugPrint('Online stock fetch failed: $e');
      _onlineStatuses = [];
    }
    _isOnlineLoading = false;
    notifyListeners();
  }

  Future<String> getInventoryInsight() async {
    return _aiService.inventoryInsight(_medicines);
  }

  Future<String> askAI(String prompt) async {
    return _aiService.answerPrompt(prompt, _medicines);
  }

  Future<void> _loadMedicines() async {
    _isLoading = true;
    notifyListeners();
    try {
      final box = _hiveService.getMedicineBox();
      final list = box.values.toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _medicines = list;
      if (_medicines.isEmpty) {
        await _seedSampleData();
      }
    } catch (e) {
      debugPrint('Error loading medicines: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _seedSampleData() async {
    final sampleData = [
      Medicine(
        id: const Uuid().v4(),
        name: 'Zincovit Syrup',
        barcode: 'ZV-001',
        quantity: 12,
        price: 18.50,
        expiryDate: DateTime.now().add(const Duration(days: 78)),
        supplier: 'Vital Health Supplies',
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        category: 'Vitamins & Supplements',
        reorderThreshold: 8,
        notes: 'Store in a cool place. Keep out of children’s reach.',
        imageUrl:
            'https://images.unsplash.com/photo-1580281657521-93a5c169abbf?auto=format&fit=crop&w=800&q=80',
        availableOnline: true,
        location: 'Shelf A2',
        description:
            'A fast-absorbing syrup with vitamins and zinc for daily immunity support.',
        benefits:
            'Supports immune function, reduces fatigue, and helps micronutrient replenishment.',
        dosageForm: 'Syrup',
        sku: 'ZV-SYR-12',
        manufacturer: 'WellMe Pharma',
      ),
      Medicine(
        id: const Uuid().v4(),
        name: 'Paracetamol 500mg',
        barcode: 'PCM-500',
        quantity: 42,
        price: 3.20,
        expiryDate: DateTime.now().add(const Duration(days: 240)),
        supplier: 'Metro Pharmacy Hub',
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
        category: 'Analgesics',
        reorderThreshold: 15,
        notes: 'Keep away from moisture.',
        imageUrl:
            'https://images.unsplash.com/photo-1580281657464-9854aa9f9aae?auto=format&fit=crop&w=800&q=80',
        availableOnline: true,
        location: 'Shelf B1',
        description: 'Rapid relief for pain and fever in adults and children.',
        benefits: 'Quick fever reduction and pain relief for common aches.',
        dosageForm: 'Tablet',
        sku: 'PCM-500-TAB',
        manufacturer: 'SafeMeds Ltd.',
      ),
      Medicine(
        id: const Uuid().v4(),
        name: 'Cough Relief Capsule',
        barcode: 'CRC-010',
        quantity: 6,
        price: 25.00,
        expiryDate: DateTime.now().add(const Duration(days: 22)),
        supplier: 'Wellness Wholesale',
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        category: 'Cold & Flu',
        reorderThreshold: 10,
        notes: 'A portion of this batch is expiring soon.',
        imageUrl:
            'https://images.unsplash.com/photo-1580281657627-2c1ec27253b0?auto=format&fit=crop&w=800&q=80',
        availableOnline: false,
        location: 'Shelf C3',
        description:
            'Herbal cough relief to ease throat irritation and support breathing.',
        benefits:
            'Soothes cough, reduces throat irritation, and supports natural recovery.',
        dosageForm: 'Capsule',
        sku: 'CRC-010-CAP',
        manufacturer: 'NatureCare Pharmaceuticals',
      ),
    ];

    final box = _hiveService.getMedicineBox();
    for (final item in sampleData) {
      await box.put(item.id, item);
    }
    _medicines = sampleData;
  }

  Future<void> addMedicine(Medicine medicine) async {
    final box = _hiveService.getMedicineBox();
    await box.put(medicine.id, medicine);
    _hasCheckedAlerts = false;
    await _loadMedicines();
  }

  Future<void> updateQuantity(String id, int delta) async {
    final box = _hiveService.getMedicineBox();
    final medicine = box.get(id);
    if (medicine != null) {
      final newQuantity = (medicine.quantity + delta).clamp(0, 999999);
      final updated = medicine.copyWith(
        quantity: newQuantity,
        lastRestockDate: delta > 0 ? DateTime.now() : medicine.lastRestockDate,
      );
      await box.put(id, updated);
      _hasCheckedAlerts = false;
      await _loadMedicines();
    }
  }

  Future<void> deleteMedicine(String id) async {
    final box = _hiveService.getMedicineBox();
    await box.delete(id);
    await _loadMedicines();
  }

  Future<void> deleteAllMedicines() async {
    final box = _hiveService.getMedicineBox();
    await box.clear();
    await _loadMedicines();
  }
}
