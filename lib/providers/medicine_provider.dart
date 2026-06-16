import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_stock_alert/models/medicine.dart';
import 'package:pharmacy_stock_alert/services/database_service.dart';
import 'package:pharmacy_stock_alert/services/notification_service.dart';
import 'package:pharmacy_stock_alert/services/ai_service.dart';

final medicineListProvider =
    AsyncNotifierProvider<MedicineListNotifier, List<Medicine>>(
  MedicineListNotifier.new,
);

class MedicineListNotifier extends AsyncNotifier<List<Medicine>> {
  late final DatabaseService _databaseService;

  @override
  Future<List<Medicine>> build() async {
    _databaseService = DatabaseService.instance;
    return _loadMedicines();
  }

  Future<List<Medicine>> _loadMedicines() async {
    final medicines = _databaseService.getAllMedicines();
    medicines.sort((a, b) => a.name.compareTo(b.name));
    return medicines;
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_loadMedicines);
  }

  Future<void> addMedicine(Medicine medicine) async {
    state = const AsyncValue.loading();
    await _databaseService.addMedicine(medicine);
    state = await AsyncValue.guard(_loadMedicines);
  }

  Future<void> updateMedicine(Medicine medicine) async {
    state = const AsyncValue.loading();
    await _databaseService.updateMedicine(medicine);
    state = await AsyncValue.guard(_loadMedicines);
  }

  Future<void> deleteMedicine(String id) async {
    state = const AsyncValue.loading();
    await _databaseService.deleteMedicine(id);
    state = await AsyncValue.guard(_loadMedicines);
  }

  Future<void> deleteAllMedicines() async {
    state = const AsyncValue.loading();
    await _databaseService.deleteAllMedicines();
    state = await AsyncValue.guard(_loadMedicines);
  }

  Future<void> updateQuantity(String id, int delta) async {
    state = const AsyncValue.loading();
    try {
      final list = _databaseService.getAllMedicines();
      final idx = list.indexWhere((m) => m.id == id);
      if (idx == -1) return;
      final current = list[idx];
      final newQty = (current.quantity + delta).clamp(0, 999999);
      final updated = current.copyWith(
          quantity: newQty,
          lastRestockDate:
              delta > 0 ? DateTime.now() : current.lastRestockDate);
      await _databaseService.updateMedicine(updated);
    } catch (e) {
      // ignore
    }
    state = await AsyncValue.guard(_loadMedicines);
  }

  Future<void> sendTestNotification() async {
    await NotificationService.instance.showAlert(
      title: 'Pharmacy Alerts',
      body: 'This is a test notification from Pharmacy Stock Alert.',
    );
  }

  Future<String> getInventoryInsight() async {
    final list = state.value ?? await _loadMedicines();
    const ai = AIService();
    return await ai.inventoryInsight(list);
  }

  Future<String> askAI(String prompt) async {
    final list = state.value ?? await _loadMedicines();
    const ai = AIService();
    return await ai.answerPrompt(prompt, list);
  }

  // Computed lists for expiry status
  List<Medicine> get expiringMedicines =>
      (state.value ?? []).where((m) => m.isExpiringSoon).toList();

  List<Medicine> get expiredMedicines =>
      (state.value ?? []).where((m) => m.isExpired).toList();

  String getExpiryStatus(Medicine m) {
    if (m.isExpired) return 'Expired';
    if (m.isExpiringSoon) return 'Expiring Soon';
    return 'Safe';
  }
}
