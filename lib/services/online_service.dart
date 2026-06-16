import 'dart:math';
import 'package:http/http.dart' as http;
import '../models/medicine.dart';
import '../models/online_stock_status.dart';

class OnlineService {
  final http.Client _client;

  OnlineService({http.Client? client}) : _client = client ?? http.Client();

  final List<String> _suppliers = [
    'Accra Medical Supplies',
    'Tema Pharmacy Traders',
    'Kumasi Health Distributors',
    'Ashanti Pharma Hub',
    'Cape Coast Medical',
  ];

  final List<String> _searchHosts = [
    'https://www.jumia.com.gh/catalog/?q=',
    'https://mall.ghanaweb.com/search?q=',
    'https://www.souq.com/gh-en/search?query=',
    'https://www.ghbarlel.com/search?q=',
  ];

  Future<List<OnlineStockStatus>> fetchOnlineStockStatus(
      List<Medicine> medicines) async {
    final random = Random(DateTime.now().millisecondsSinceEpoch);
    final statuses = <OnlineStockStatus>[];

    for (final medicine in medicines) {
      final available = random.nextBool();
      final supplierStock = available ? random.nextInt(70) + 15 : 0;
      final priceFluctuation = 0.7 + random.nextDouble() * 0.5;
      final supplierName = _suppliers[random.nextInt(_suppliers.length)];
      final host = _searchHosts[random.nextInt(_searchHosts.length)];
      final onlineUrl = '$host${Uri.encodeQueryComponent(medicine.name)}';

      statuses.add(OnlineStockStatus(
        medicineId: medicine.id,
        name: medicine.name,
        available: available,
        supplierStock: supplierStock,
        supplierPrice: (medicine.price * priceFluctuation).clamp(1.0, 9999.0),
        expectedDeliveryDays:
            available ? random.nextInt(3) + 1 : random.nextInt(7) + 4,
        supplierName: supplierName,
        onlineUrl: onlineUrl,
      ));
    }

    try {
      final request = Uri.parse('https://httpbin.org/get');
      final response =
          await _client.get(request).timeout(const Duration(seconds: 5));
      if (response.statusCode != 200) {
        throw Exception('Service ping failed');
      }
    } catch (_) {
      // If network is unavailable, still return local simulation.
    }

    return statuses;
  }
}
