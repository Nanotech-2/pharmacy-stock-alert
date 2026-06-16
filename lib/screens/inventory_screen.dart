import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pharmacy_stock_alert/providers/medicine_provider.dart';
import '../models/medicine.dart';
import 'product_detail_screen.dart';

enum InventoryFilter { all, lowStock, expiringSoon, reorderNeeded }

class InventoryScreen extends ConsumerWidget {
  final InventoryFilter filter;

  const InventoryScreen({super.key, this.filter = InventoryFilter.all});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final medicinesState = ref.watch(medicineListProvider);

    return medicinesState.when(
      loading: () => Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
            title: const Text('Inventory'),
            backgroundColor: Colors.teal.withValues(alpha: 0.8)),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, st) =>
          Scaffold(body: Center(child: Text('Error loading medicines: $e'))),
      data: (allMedicines) {
        List<Medicine> medicines;
        String title;

        switch (filter) {
          case InventoryFilter.lowStock:
            medicines = allMedicines.where((m) => m.isLowStock).toList();
            title = 'Low Stock Alert';
            break;
          case InventoryFilter.expiringSoon:
            medicines = allMedicines.where((m) => m.isExpiringSoon).toList();
            title = 'Expiring Soon';
            break;
          case InventoryFilter.reorderNeeded:
            medicines = allMedicines.where((m) => m.needsReorder).toList();
            title = 'Reorder Needed';
            break;
          case InventoryFilter.all:
            medicines = allMedicines;
            title = 'Inventory';
            break;
        }

        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            backgroundColor: Colors.teal.withValues(alpha: 0.8),
            elevation: 0,
            title: Text(title,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.white)),
            iconTheme: const IconThemeData(color: Colors.white),
            actions: [
              IconButton(
                icon:
                    const Icon(Icons.delete_sweep_rounded, color: Colors.white),
                tooltip: 'Clear All',
                onPressed: () => _confirmClearAll(context, ref),
              ),
              IconButton(
                icon: const Icon(Icons.refresh, color: Colors.white),
                onPressed: () =>
                    ref.read(medicineListProvider.notifier).refresh(),
              )
            ],
          ),
          body: Stack(
            children: [
              Positioned.fill(
                child: Image.network(
                  'https://images.unsplash.com/photo-1576091160550-2173dba999ef?q=80&w=1000&auto=format&fit=crop',
                  fit: BoxFit.cover,
                ),
              ),
              Positioned.fill(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                  child: Container(color: Colors.white.withValues(alpha: 0.3)),
                ),
              ),
              medicines.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.inventory_2_outlined,
                              size: 100,
                              color: Colors.teal.withValues(alpha: 0.4)),
                          const SizedBox(height: 16),
                          Text('No medicines found.',
                              style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.teal[800],
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 110, 12, 80),
                      itemCount: medicines.length,
                      itemBuilder: (context, index) {
                        final medicine = medicines[index];
                        final isLowStock = medicine.quantity <= 5;
                        final isExpiringSoon = medicine.expiryDate.isBefore(
                            DateTime.now().add(const Duration(days: 30)));

                        Color cardOverlayColor =
                            Colors.white.withValues(alpha: 0.85);
                        Color accentColor = Colors.teal;
                        String statusLabel = '';
                        IconData statusIcon = Icons.medication_rounded;

                        if (isLowStock && isExpiringSoon) {
                          cardOverlayColor =
                              Colors.red[50]!.withValues(alpha: 0.9);
                          accentColor = Colors.red[900]!;
                          statusLabel = 'CRITICAL';
                          statusIcon = Icons.report_gmailerrorred_rounded;
                        } else if (isLowStock) {
                          cardOverlayColor =
                              Colors.orange[50]!.withValues(alpha: 0.9);
                          accentColor = Colors.orange[900]!;
                          statusLabel = 'LOW STOCK';
                          statusIcon = Icons.trending_down_rounded;
                        } else if (isExpiringSoon) {
                          cardOverlayColor =
                              Colors.amber[50]!.withValues(alpha: 0.9);
                          accentColor = Colors.amber[900]!;
                          statusLabel = 'EXPIRING';
                          statusIcon = Icons.history_toggle_off_rounded;
                        }

                        return Container(
                          margin: const EdgeInsets.symmetric(vertical: 10),
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            border: statusLabel.isNotEmpty
                                ? Border.all(
                                    color: accentColor.withValues(alpha: 0.5),
                                    width: 2)
                                : null,
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.12),
                                  blurRadius: 12,
                                  offset: const Offset(0, 6)),
                            ],
                          ),
                          child: Material(
                            child: InkWell(
                              onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => ProductDetailScreen(
                                          medicine: medicine))),
                              child: Stack(children: [
                                Positioned.fill(
                                  child: Image.network(
                                      'https://images.unsplash.com/photo-1587854692152-cbe660dbbb88?q=80&w=500&auto=format&fit=crop',
                                      fit: BoxFit.cover),
                                ),
                                Positioned.fill(
                                  child: BackdropFilter(
                                      filter: ImageFilter.blur(
                                          sigmaX: 4, sigmaY: 4),
                                      child:
                                          Container(color: cardOverlayColor)),
                                ),
                                if (statusLabel.isNotEmpty)
                                  Positioned(
                                    top: 0,
                                    right: 20,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                          color: accentColor,
                                          borderRadius: const BorderRadius.only(
                                              bottomLeft: Radius.circular(12),
                                              bottomRight:
                                                  Radius.circular(12))),
                                      child: const Text(''),
                                    ),
                                  ),
                                Padding(
                                  padding: const EdgeInsets.all(18),
                                  child: Row(children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                          color: accentColor.withValues(
                                              alpha: 0.1),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                              color: accentColor.withValues(
                                                  alpha: 0.2))),
                                      child: Icon(statusIcon,
                                          color: accentColor, size: 30),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(medicine.name,
                                                style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 20,
                                                    color:
                                                        Colors.blueGrey[900])),
                                            const SizedBox(height: 8),
                                            Row(children: [
                                              _InfoBadge(
                                                  icon: Icons
                                                      .inventory_2_outlined,
                                                  text:
                                                      '${medicine.quantity} left',
                                                  color: isLowStock
                                                      ? Colors.red[700]!
                                                      : Colors.teal[700]!,
                                                  isBold: isLowStock),
                                              const SizedBox(width: 14),
                                              _InfoBadge(
                                                  icon: Icons.payments_outlined,
                                                  text:
                                                      '\$${medicine.price.toStringAsFixed(2)}',
                                                  color: Colors.blueGrey[700]!),
                                            ]),
                                            const SizedBox(height: 8),
                                            Wrap(
                                                spacing: 8,
                                                runSpacing: 8,
                                                children: [
                                                  Chip(
                                                      label: Text(
                                                          medicine.category),
                                                      visualDensity:
                                                          VisualDensity.compact,
                                                      backgroundColor:
                                                          Colors
                                                              .blueGrey
                                                              .withValues(
                                                                  alpha: 0.1),
                                                      labelStyle:
                                                          const TextStyle(
                                                              fontSize: 12,
                                                              color: Colors
                                                                  .black87)),
                                                  if (medicine
                                                      .location.isNotEmpty)
                                                    Chip(
                                                        label: Text(
                                                            medicine.location),
                                                        visualDensity:
                                                            VisualDensity
                                                                .compact,
                                                        backgroundColor: Colors
                                                            .teal
                                                            .withValues(
                                                                alpha: 0.12),
                                                        labelStyle:
                                                            const TextStyle(
                                                                fontSize: 12,
                                                                color: Colors
                                                                    .teal)),
                                                  if (medicine.availableOnline)
                                                    Chip(
                                                        label: const Text(
                                                            'Online'),
                                                        visualDensity:
                                                            VisualDensity
                                                                .compact,
                                                        backgroundColor: Colors
                                                            .green
                                                            .withValues(
                                                                alpha: 0.12),
                                                        labelStyle:
                                                            const TextStyle(
                                                                fontSize: 12,
                                                                color: Colors
                                                                    .green)),
                                                ]),
                                            const SizedBox(height: 8),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 4),
                                              decoration: BoxDecoration(
                                                  color: isExpiringSoon
                                                      ? Colors.red[50]
                                                      : Colors.grey[100],
                                                  borderRadius:
                                                      BorderRadius.circular(8)),
                                              child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Icon(
                                                        Icons
                                                            .event_note_rounded,
                                                        size: 14,
                                                        color: isExpiringSoon
                                                            ? Colors.red
                                                            : Colors.grey[600]),
                                                    const SizedBox(width: 6),
                                                    Text(
                                                        'Exp: ${DateFormat('dd MMM yyyy').format(medicine.expiryDate)}',
                                                        style: TextStyle(
                                                            color: isExpiringSoon
                                                                ? Colors
                                                                    .red[700]
                                                                : Colors
                                                                    .grey[800],
                                                            fontWeight:
                                                                isExpiringSoon
                                                                    ? FontWeight
                                                                        .bold
                                                                    : FontWeight
                                                                        .w500,
                                                            fontSize: 12)),
                                                  ]),
                                            ),
                                            if (medicine.notes.isNotEmpty) ...[
                                              const SizedBox(height: 8),
                                              Text('Notes: ${medicine.notes}',
                                                  style: TextStyle(
                                                      color: Colors.grey[800],
                                                      fontSize: 13)),
                                            ],
                                          ]),
                                    ),
                                    Column(children: [
                                      _QtyAction(
                                          icon: Icons.add_circle,
                                          color: Colors.teal[600]!,
                                          onPressed: () => ref
                                              .read(
                                                  medicineListProvider.notifier)
                                              .updateQuantity(medicine.id, 1)),
                                      const SizedBox(height: 8),
                                      _QtyAction(
                                          icon: Icons.remove_circle,
                                          color: Colors.red[400]!,
                                          onPressed: () => ref
                                              .read(
                                                  medicineListProvider.notifier)
                                              .updateQuantity(medicine.id, -1)),
                                    ]),
                                  ]),
                                ),
                                Positioned(
                                  right: 0,
                                  bottom: 0,
                                  child: IconButton(
                                      icon: Icon(Icons.delete_outline_rounded,
                                          size: 20,
                                          color: Colors.red
                                              .withValues(alpha: 0.5)),
                                      onPressed: () => _confirmDelete(
                                          context, ref, medicine.id)),
                                ),
                              ]),
                            ),
                          ),
                        );
                      },
                    ),
            ],
          ),
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Medicine?'),
        content: const Text(
            'Are you sure you want to remove this item from inventory?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              ref.read(medicineListProvider.notifier).deleteMedicine(id);
              Navigator.pop(ctx);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _confirmClearAll(BuildContext context, WidgetRef ref) {
    final current = ref.read(medicineListProvider);
    final isEmpty = current.asData?.value.isEmpty ?? true;
    if (isEmpty) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear Entire Inventory?'),
        content: const Text(
            'This will permanently delete ALL medicines. This action cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              ref.read(medicineListProvider.notifier).deleteAllMedicines();
              Navigator.pop(ctx);
            },
            child: const Text('Clear All', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _InfoBadge extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  final bool isBold;

  const _InfoBadge(
      {required this.icon,
      required this.text,
      required this.color,
      this.isBold = false});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Icon(icon, size: 14, color: color.withValues(alpha: 0.7)),
      const SizedBox(width: 4),
      Text(text,
          style: TextStyle(
              color: color,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: 14))
    ]);
  }
}

class _QtyAction extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  const _QtyAction(
      {required this.icon, required this.color, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButton(
        icon: Icon(icon, color: color, size: 26),
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints());
  }
}
