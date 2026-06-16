import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' hide Provider;
import 'package:pharmacy_stock_alert/providers/medicine_provider.dart';
import 'package:pharmacy_stock_alert/providers/online_provider.dart';
import '../providers/auth_provider.dart';
import '../screens/inventory_screen.dart';
import '../screens/add_medicine_screen.dart';
import '../screens/assistant_screen.dart';
import '../screens/online_tracking_screen.dart';
import '../screens/settings_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  // --- MAIN BACKGROUND IMAGE ---
  final String backgroundImageUrl =
      'https://images.unsplash.com/photo-1586015555751-63bb77f4322a?q=80&w=1000&auto=format&fit=crop';

  void _showNotifications(BuildContext context, List medicines) {
    final lowStockCount =
        medicines.where((m) => (m as dynamic).isLowStock).length;
    final expiringSoonCount = medicines
        .where((m) => (m as dynamic)
            .expiryDate
            .isBefore(DateTime.now().add(const Duration(days: 30))))
        .length;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24.0),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Stock Alerts',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  )
                ],
              ),
              const SizedBox(height: 20),
              if (lowStockCount == 0 && expiringSoonCount == 0)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Text('All stock levels are optimal!'),
                  ),
                )
              else ...[
                _buildAlertTile(
                  context,
                  'Low Stock Items',
                  '$lowStockCount items are running low',
                  Icons.report_problem_rounded,
                  Colors.red,
                  () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const InventoryScreen(
                            filter: InventoryFilter.lowStock),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                _buildAlertTile(
                  context,
                  'Expiring Soon',
                  '$expiringSoonCount items expire within 30 days',
                  Icons.history_toggle_off_rounded,
                  Colors.orange,
                  () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const InventoryScreen(
                            filter: InventoryFilter.expiringSoon),
                      ),
                    );
                  },
                ),
              ],
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAlertTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      tileColor: Colors.grey[50],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    );
  }

  Widget _buildStatusCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required String description,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: color.withValues(alpha: 0.14),
                  child: Icon(icon, size: 20, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                ),
                if (onTap != null)
                  Icon(Icons.arrow_forward_ios,
                      size: 16, color: color.withValues(alpha: 0.8)),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              value,
              style: TextStyle(
                  fontSize: 28, fontWeight: FontWeight.bold, color: color),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncMedicines = ref.watch(medicineListProvider);
    final medicines = asyncMedicines.value ?? <dynamic>[];

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.teal.shade800,
        elevation: 0,
        title: const Text('Pharmacy Stock Alert',
            style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.1)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_active_outlined),
            onPressed: () => _showNotifications(context, medicines),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()));
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.network(
              backgroundImageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  Container(color: Colors.teal[50]),
            ),
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
              child: Container(
                color: Colors.white.withValues(alpha: 0.3),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildVisualHeader(context),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24.0, vertical: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.96),
                                  borderRadius: BorderRadius.circular(26),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.06),
                                      blurRadius: 18,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Hello,',
                                        style: TextStyle(
                                            fontSize: 16,
                                            color: Colors.black54)),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Good day, ${ref.watch(authChangeNotifierProvider).profile.name}',
                                      style: const TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      '${ref.watch(authChangeNotifierProvider).profile.pharmacyName} • Accra',
                                      style: const TextStyle(
                                          fontSize: 14, color: Colors.black54),
                                    ),
                                    const SizedBox(height: 16),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildInfoBadge(
                                              Icons.currency_exchange,
                                              'Assets',
                                              '₵${medicines.fold<double>(0, (sum, m) => sum + ((m as dynamic).price * (m as dynamic).quantity)).toStringAsFixed(2)}'),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: _buildInfoBadge(
                                              Icons.local_shipping,
                                              'Suppliers',
                                              '${medicines.where((m) => (m as dynamic).availableOnline).length} live'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatusCard(
                                context,
                                title: 'Reorder Needed',
                                value:
                                    '${medicines.where((m) => (m as dynamic).needsReorder).length}',
                                icon: Icons.refresh,
                                color: Colors.orange,
                                description: 'Urgent restock',
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const InventoryScreen(
                                          filter:
                                              InventoryFilter.reorderNeeded),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildStatusCard(
                                context,
                                title: 'Expiring',
                                value:
                                    '${medicines.where((m) => (m as dynamic).expiryDate.isBefore(DateTime.now().add(const Duration(days: 30)))).length}',
                                icon: Icons.timer,
                                color: Colors.deepOrange,
                                description: 'Next 30 days',
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const InventoryScreen(
                                          filter: InventoryFilter.expiringSoon),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatusCard(
                                context,
                                title: 'Low Stock',
                                value:
                                    '${medicines.where((m) => (m as dynamic).isLowStock).length}',
                                icon: Icons.report_problem,
                                color: Colors.redAccent,
                                description: 'Reorder soon',
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const InventoryScreen(
                                          filter: InventoryFilter.lowStock),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildStatusCard(
                                context,
                                title: 'Suppliers',
                                value:
                                    '${medicines.where((m) => (m as dynamic).availableOnline).length}',
                                icon: Icons.storefront,
                                color: Colors.green,
                                description: 'Live sources',
                                onTap: () {
                                  ref
                                      .read(onlineStatusProvider.notifier)
                                      .refresh();
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) =>
                                            const OnlineTrackingScreen()),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        const Text('Quick Actions',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            _buildQuickAction(context, Icons.inventory,
                                'Inventory', Colors.teal, () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const InventoryScreen()));
                            }),
                            _buildQuickAction(context, Icons.add_box,
                                'Add Stock', Colors.blueAccent, () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) =>
                                          const AddMedicineScreen()));
                            }),
                            _buildQuickAction(context, Icons.smart_toy_outlined,
                                'AI Help', Colors.indigo, () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const AssistantScreen()));
                            }),
                            _buildQuickAction(context, Icons.cloud_sync,
                                'Online Stock', Colors.green, () {
                              ref.read(onlineStatusProvider.notifier).refresh();
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) =>
                                          const OnlineTrackingScreen()));
                            }),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisualHeader(BuildContext context) {
    const String pharmacistImageUrl =
        'https://images.unsplash.com/photo-1739289696449-cba3a5ef085d?w=600&auto=format&fit=crop&q';

    return Container(
      height: 180,
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
          color: Colors.teal,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            )
          ]),
      child: Stack(
        children: [
          // 1. Pharmacist Image
          Positioned.fill(
            child: Image.network(
              pharmacistImageUrl,
              fit: BoxFit.cover,
            ),
          ),
          // 2. Blur and Tint
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(
                  sigmaX: 1.5,
                  sigmaY: 1.5), // Reduced blur to see the person better
              child: Container(
                color: Colors.teal.withValues(alpha: 0.35), // Lighter tint
              ),
            ),
          ),
          Positioned(
            right: -20,
            top: -20,
            child: Icon(Icons.medical_services_outlined,
                size: 150, color: Colors.white.withValues(alpha: 0.1)),
          ),
          Positioned(
            left: 20,
            top: 40,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome Back!',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(
                            blurRadius: 8,
                            color: Colors.black45,
                            offset: Offset(2, 2))
                      ]),
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: Colors.white.withValues(alpha: 0.3)),
                  ),
                  child: const Text(
                    'Pharmacist Dashboard',
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoBadge(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: Colors.teal.withValues(alpha: 0.15),
            child: Icon(icon, color: Colors.teal, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style:
                        const TextStyle(fontSize: 12, color: Colors.black54)),
                const SizedBox(height: 4),
                Text(value,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAction(BuildContext context, IconData icon, String label,
      Color color, VoidCallback onTap) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          width: (MediaQuery.of(context).size.width - 80) / 2,
          height: 110,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                    backgroundColor: Colors.white.withValues(alpha: 0.24),
                    child: Icon(icon, color: Colors.white)),
                const Spacer(),
                Text(label,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
