import 'package:flutter/widgets.dart';
import 'package:workmanager/workmanager.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:path_provider/path_provider.dart';
import 'package:hive/hive.dart';
import 'package:pharmacy_stock_alert/models/medicine.dart';
import 'package:pharmacy_stock_alert/services/notification_service.dart';

const String stockCheckTask = 'stockCheckTask';
const String expiryCheckTask = 'checkExpiry';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();
    tzdata.initializeTimeZones();

    final appDocDir = await getApplicationDocumentsDirectory();
    Hive.init(appDocDir.path);
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(MedicineAdapter());
    }

    final medicineBox = await Hive.openBox<Medicine>('medicines');
    final medicines = medicineBox.values.toList();

    await NotificationService.instance.init();

    // Use a separate small box to record last-notified dates to avoid spamming
    final settingsBox = await Hive.openBox('app_settings');

    if (task == stockCheckTask) {
      final lowStockItems = medicines.where((m) => m.isLowStock).toList();
      if (lowStockItems.isNotEmpty) {
        await NotificationService.instance.showAlert(
          title: 'Stock Level Alert',
          body: '${lowStockItems.length} medicine(s) need reorder attention.',
        );
      }
    } else if (task == expiryCheckTask) {
      // Expiry check: notify for expiring soon and expired, once per day per medicine
      final nowLoc = tz.getLocation('Africa/Accra');
      final now = tz.TZDateTime.now(nowLoc);
      final todayKey = '${now.year}-${now.month}-${now.day}';

      for (final m in medicines) {
        final key = 'expiry_notified_${m.id}';
        final last = settingsBox.get(key) as String?;

        if (m.isExpired) {
          // If already notified today for expiry, skip
          if (last == todayKey) continue;
          await NotificationService.instance.showExpiryNotification(
            title: 'Expired: ${m.name}',
            body: '${m.name} expired ${-m.daysUntilExpiry()} days ago',
          );
          await settingsBox.put(key, todayKey);
        } else if (m.isExpiringSoon) {
          if (last == todayKey) continue;
          final days = m.daysUntilExpiry();
          await NotificationService.instance.showExpiryNotification(
            title: 'Expiry Soon: ${m.name}',
            body: '${m.name} expires in $days day${days == 1 ? '' : 's'}',
          );
          await settingsBox.put(key, todayKey);
        }
      }
    }

    await medicineBox.close();
    await settingsBox.close();
    return Future.value(true);
  });
}

class BackgroundService {
  BackgroundService._();

  static Future<void> initialize() async {
    await Workmanager().initialize(
      callbackDispatcher,
      isInDebugMode: false,
    );

    // Register stock check (frequent)
    await Workmanager().registerPeriodicTask(
      'pharmacyStockPeriodicTask',
      stockCheckTask,
      frequency: const Duration(minutes: 15),
      existingWorkPolicy: ExistingWorkPolicy.keep,
      constraints: Constraints(
        networkType: NetworkType.connected,
      ),
    );

    // Register daily expiry check at approximately 8:00 AM Accra time
    tzdata.initializeTimeZones();
    final loc = tz.getLocation('Africa/Accra');
    final now = tz.TZDateTime.now(loc);
    var next8 = tz.TZDateTime(loc, now.year, now.month, now.day, 8);
    if (now.isAfter(next8)) next8 = next8.add(const Duration(days: 1));
    final initialDelay = next8.difference(now);

    await Workmanager().registerPeriodicTask(
      'pharmacyExpiryDailyTask',
      expiryCheckTask,
      frequency: const Duration(days: 1),
      initialDelay: initialDelay,
      existingWorkPolicy: ExistingWorkPolicy.keep,
      constraints: Constraints(
        networkType: NetworkType.connected,
      ),
    );
  }
}
