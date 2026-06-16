import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:pharmacy_stock_alert/services/firebase_service.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:pharmacy_stock_alert/models/medicine.dart';
import 'package:pharmacy_stock_alert/screens/home_screen.dart';
import 'package:pharmacy_stock_alert/services/background_service.dart';
import 'package:pharmacy_stock_alert/services/database_service.dart';
import 'package:pharmacy_stock_alert/services/notification_service.dart';
import 'package:pharmacy_stock_alert/services/pharmacy_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Firebase before other services
  await Firebase.initializeApp();
  // Register background message handler
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  await Hive.initFlutter();
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(MedicineAdapter());
  }

  await NotificationService.instance.init();
  await DatabaseService.instance.init();
  await PharmacyService.instance.init();
  await BackgroundService.initialize();

  runApp(const ProviderScope(child: PharmacyStockAlertApp()));
}

class PharmacyStockAlertApp extends StatelessWidget {
  const PharmacyStockAlertApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pharmacy Stock Alert',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          primary: Colors.teal,
          secondary: Colors.orangeAccent,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
          elevation: 2,
        ),
      ),
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
