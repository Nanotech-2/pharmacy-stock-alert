class OnlineStockStatus {
  final String medicineId;
  final String name;
  final bool available;
  final int supplierStock;
  final double supplierPrice;
  final int expectedDeliveryDays;
  final String supplierName;
  final String onlineUrl;

  OnlineStockStatus({
    required this.medicineId,
    required this.name,
    required this.available,
    required this.supplierStock,
    required this.supplierPrice,
    required this.expectedDeliveryDays,
    required this.supplierName,
    required this.onlineUrl,
  });
}
