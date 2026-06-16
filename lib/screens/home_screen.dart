import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_stock_alert/models/medicine.dart';
import 'package:pharmacy_stock_alert/providers/medicine_provider.dart';
import 'package:pharmacy_stock_alert/screens/settings_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final medicineState = ref.watch(medicineListProvider);

    return medicineState.when(
      data: (medicines) {
        final lowStock = medicines.where((m) => m.isLowStock).toList();
        final expiring = medicines.where((m) => m.isExpiringSoon).toList();
        final expired = medicines.where((m) => m.isExpired).toList();

        if (medicines.isEmpty) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Pharmacy Stock Alert'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.settings),
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => const SettingsScreen())),
                ),
              ],
            ),
            body: const Center(child: Text('No medicines available yet.')),
          );
        }

        return DefaultTabController(
          length: 4,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Pharmacy Stock Alert'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.settings),
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => const SettingsScreen())),
                ),
              ],
              bottom: TabBar(
                isScrollable: true,
                tabs: [
                  const Tab(text: 'All'),
                  Tab(text: 'Low Stock (${lowStock.length})'),
                  Tab(text: 'Expiring Soon (${expiring.length})'),
                  Tab(text: 'Expired (${expired.length})'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _buildListView(medicines),
                _buildListView(lowStock),
                _buildListView(expiring),
                _buildListView(expired),
              ],
            ),
            floatingActionButton: FloatingActionButton.extended(
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh'),
              onPressed: () =>
                  ref.read(medicineListProvider.notifier).refresh(),
            ),
          ),
        );
      },
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, stack) => Scaffold(
          body: Center(child: Text('Error loading medicines: $error'))),
    );
  }

  Widget _buildListView(List<Medicine> medicines) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: medicines.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final medicine = medicines[index];
        return MedicineCard(medicine: medicine);
      },
    );
  }
}

class MedicineCard extends StatelessWidget {
  const MedicineCard({super.key, required this.medicine});

  final Medicine medicine;

  @override
  Widget build(BuildContext context) {
    String statusText;
    Color statusColor;
    if (medicine.isExpired) {
      statusText = 'Expired';
      statusColor = Colors.red.shade700;
    } else if (medicine.isExpiringSoon) {
      statusText = 'Expiring soon';
      statusColor = Colors.orange.shade700;
    } else if (medicine.isLowStock) {
      statusText = 'Low stock';
      statusColor = Colors.red.shade700;
    } else {
      statusText = 'Healthy';
      statusColor = Colors.green.shade700;
    }

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    medicine.name,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
                Chip(
                  label: Text(statusText),
                  backgroundColor: statusColor.withValues(alpha: 0.12),
                  labelStyle: TextStyle(color: statusColor),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Stock: ${medicine.currentStock} ${medicine.unit}'),
            const SizedBox(height: 4),
            Text('Reorder threshold: ${medicine.reorderThreshold}'),
            const SizedBox(height: 4),
            Text(
                'Expiry: ${medicine.expiryDate.toLocal().toString().split(' ')[0]}'),
            const SizedBox(height: 4),
            // Show days until expiry if applicable
            if (!medicine.isExpired)
              Text(
                  'Expires in ${medicine.daysUntilExpiry()} day${medicine.daysUntilExpiry() == 1 ? '' : 's'}'),
            if (medicine.isExpired)
              Text(
                  'Expired ${-medicine.daysUntilExpiry()} day${medicine.daysUntilExpiry() == -1 ? '' : 's'}'),
            const SizedBox(height: 4),
            Text('Supplier: ${medicine.supplier}'),
          ],
        ),
      ),
    );
  }
}
