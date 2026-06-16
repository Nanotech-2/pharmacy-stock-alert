import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:pharmacy_stock_alert/providers/online_provider.dart';

class OnlineTrackingScreen extends ConsumerWidget {
  const OnlineTrackingScreen({super.key});

  Future<void> _openSupplierUrl(String url) async {
    try {
      final uri = Uri.parse(url);
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('Failed to launch supplier URL: $e');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statuses = ref.watch(onlineStatusProvider);

    return statuses.when(
      loading: () => Scaffold(
          appBar: AppBar(
              title: const Text('Online Tracking'),
              backgroundColor: Colors.teal,
              actions: [
                IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: () =>
                        ref.read(onlineStatusProvider.notifier).refresh())
              ]),
          body: const Center(child: CircularProgressIndicator())),
      error: (e, st) => Scaffold(
          appBar: AppBar(
              title: const Text('Online Tracking'),
              backgroundColor: Colors.teal),
          body: Center(child: Text('Failed to load online statuses: $e'))),
      data: (list) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Online Tracking'),
            backgroundColor: Colors.teal,
            actions: [
              IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () =>
                      ref.read(onlineStatusProvider.notifier).refresh()),
            ],
          ),
          body: list.isEmpty
              ? const Center(
                  child: Text('No online stock status available yet.'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = list[index];
                    final availabilityColor =
                        item.available ? Colors.green : Colors.redAccent;
                    return Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(item.name,
                                      style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold)),
                                ),
                                Chip(
                                  label: Text(item.available
                                      ? 'Available'
                                      : 'Unavailable'),
                                  backgroundColor:
                                      availabilityColor.withValues(alpha: 0.15),
                                  labelStyle: TextStyle(
                                      color: availabilityColor,
                                      fontWeight: FontWeight.bold),
                                )
                              ],
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: [
                                _StatusBadge(
                                    icon: Icons.storefront,
                                    label: item.supplierName),
                                _StatusBadge(
                                    icon: Icons.inventory_2_outlined,
                                    label: '${item.supplierStock} units'),
                                _StatusBadge(
                                    icon: Icons.monetization_on,
                                    label:
                                        '\$${item.supplierPrice.toStringAsFixed(2)}'),
                                _StatusBadge(
                                    icon: Icons.local_shipping,
                                    label:
                                        'Delivery ${item.expectedDeliveryDays}d'),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    'Online store: ${item.onlineUrl}',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: 12, color: Colors.blueGrey),
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: () =>
                                      _openSupplierUrl(item.onlineUrl),
                                  icon: const Icon(Icons.open_in_new, size: 16),
                                  label: const Text('Open',
                                      style: TextStyle(fontSize: 12)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _StatusBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.grey[700]),
          const SizedBox(width: 6),
          Text(label,
              style: const TextStyle(fontSize: 12, color: Colors.black87)),
        ],
      ),
    );
  }
}
