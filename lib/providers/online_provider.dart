import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_stock_alert/models/online_stock_status.dart';
import 'package:pharmacy_stock_alert/services/online_service.dart';
import 'package:pharmacy_stock_alert/providers/medicine_provider.dart';

final onlineStatusProvider =
    AsyncNotifierProvider<OnlineStatusNotifier, List<OnlineStockStatus>>(
  OnlineStatusNotifier.new,
);

class OnlineStatusNotifier extends AsyncNotifier<List<OnlineStockStatus>> {
  late final OnlineService _onlineService;

  @override
  Future<List<OnlineStockStatus>> build() async {
    _onlineService = OnlineService();
    // Wait for medicines to be loaded from the medicineListProvider
    final medicines = await ref.watch(medicineListProvider.future);
    return _onlineService.fetchOnlineStockStatus(medicines);
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final medicines = await ref.watch(medicineListProvider.future);
      return _onlineService.fetchOnlineStockStatus(medicines);
    });
  }
}
