import 'package:hive/hive.dart';
import 'package:timezone/timezone.dart' as tz;

@HiveType(typeId: 0)
class Medicine {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String sku;

  @HiveField(3)
  final int quantity;

  @HiveField(4)
  final int reorderThreshold;

  @HiveField(5)
  final String unit;

  @HiveField(6)
  final DateTime expiryDate;

  @HiveField(7)
  final String supplier;

  @HiveField(8)
  final String notes;

  @HiveField(9)
  final DateTime lastUpdated;

  @HiveField(10)
  final String barcode;

  @HiveField(11)
  final double price;

  @HiveField(12)
  final DateTime createdAt;

  @HiveField(13)
  final String category;

  @HiveField(14)
  final String imageUrl;

  @HiveField(15)
  final bool availableOnline;

  @HiveField(16)
  final String location;

  @HiveField(17)
  final String description;

  @HiveField(18)
  final String benefits;

  @HiveField(19)
  final String dosageForm;

  @HiveField(20)
  final String manufacturer;

  @HiveField(21)
  final DateTime lastRestockDate;

  Medicine({
    required this.id,
    required this.name,
    required this.sku,
    int? currentStock,
    int? quantity,
    this.reorderThreshold = 0,
    this.unit = '',
    required this.expiryDate,
    required this.supplier,
    this.notes = '',
    DateTime? lastUpdated,
    this.barcode = '',
    this.price = 0.0,
    DateTime? createdAt,
    this.category = '',
    this.imageUrl = '',
    this.availableOnline = false,
    this.location = '',
    this.description = '',
    this.benefits = '',
    this.dosageForm = '',
    this.manufacturer = '',
    DateTime? lastRestockDate,
  })  : quantity = quantity ?? currentStock ?? 0,
        lastUpdated = lastUpdated ?? DateTime.now(),
        createdAt = createdAt ?? DateTime.now(),
        lastRestockDate = lastRestockDate ?? lastUpdated ?? DateTime.now();

  int get currentStock => quantity;

  bool get isLowStock => currentStock <= reorderThreshold;

  bool get isExpiringSoon {
    try {
      final loc = tz.getLocation('Africa/Accra');
      final now = tz.TZDateTime.now(loc);
      final expiryTz = tz.TZDateTime.from(expiryDate, loc);
      final diffDays = expiryTz.difference(now).inDays;
      return diffDays >= 0 && diffDays <= 30;
    } catch (_) {
      final diffDays = expiryDate.difference(DateTime.now()).inDays;
      return diffDays >= 0 && diffDays <= 30;
    }
  }

  bool get isExpired {
    try {
      final loc = tz.getLocation('Africa/Accra');
      final now = tz.TZDateTime.now(loc);
      final expiryTz = tz.TZDateTime.from(expiryDate, loc);
      return expiryTz.isBefore(now);
    } catch (_) {
      return expiryDate.isBefore(DateTime.now());
    }
  }

  int daysUntilExpiry() {
    try {
      final loc = tz.getLocation('Africa/Accra');
      final now = tz.TZDateTime.now(loc);
      final expiryTz = tz.TZDateTime.from(expiryDate, loc);
      return expiryTz.difference(now).inDays;
    } catch (_) {
      return expiryDate.difference(DateTime.now()).inDays;
    }
  }

  bool get needsReorder => isLowStock || isExpiringSoon;

  Medicine copyWith({
    String? name,
    String? sku,
    int? currentStock,
    int? quantity,
    int? reorderThreshold,
    String? unit,
    DateTime? expiryDate,
    String? supplier,
    String? notes,
    DateTime? lastUpdated,
    String? barcode,
    double? price,
    DateTime? createdAt,
    String? category,
    String? imageUrl,
    bool? availableOnline,
    String? location,
    String? description,
    String? benefits,
    String? dosageForm,
    String? manufacturer,
    DateTime? lastRestockDate,
  }) {
    final updatedQuantity = quantity ?? currentStock ?? this.quantity;
    return Medicine(
      id: id,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      quantity: updatedQuantity,
      reorderThreshold: reorderThreshold ?? this.reorderThreshold,
      unit: unit ?? this.unit,
      expiryDate: expiryDate ?? this.expiryDate,
      supplier: supplier ?? this.supplier,
      notes: notes ?? this.notes,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      barcode: barcode ?? this.barcode,
      price: price ?? this.price,
      createdAt: createdAt ?? this.createdAt,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      availableOnline: availableOnline ?? this.availableOnline,
      location: location ?? this.location,
      description: description ?? this.description,
      benefits: benefits ?? this.benefits,
      dosageForm: dosageForm ?? this.dosageForm,
      manufacturer: manufacturer ?? this.manufacturer,
      lastRestockDate: lastRestockDate ?? this.lastRestockDate,
    );
  }
}

class MedicineAdapter extends TypeAdapter<Medicine> {
  @override
  final int typeId = 0;

  @override
  Medicine read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      final field = reader.readByte();
      fields[field] = reader.read();
    }

    return Medicine(
      id: fields[0] as String,
      name: fields[1] as String,
      sku: fields[2] as String,
      currentStock: fields[3] as int?,
      quantity: fields[3] as int?,
      reorderThreshold: fields[4] as int,
      unit: fields[5] as String,
      expiryDate: fields[6] as DateTime,
      supplier: fields[7] as String,
      notes: fields[8] as String? ?? '',
      lastUpdated: fields[9] as DateTime,
      barcode: fields[10] as String? ?? '',
      price: fields[11] as double? ?? 0.0,
      createdAt: fields[12] as DateTime? ?? fields[9] as DateTime,
      category: fields[13] as String? ?? '',
      imageUrl: fields[14] as String? ?? '',
      availableOnline: fields[15] as bool? ?? false,
      location: fields[16] as String? ?? '',
      description: fields[17] as String? ?? '',
      benefits: fields[18] as String? ?? '',
      dosageForm: fields[19] as String? ?? '',
      manufacturer: fields[20] as String? ?? '',
      lastRestockDate: fields[21] as DateTime? ?? fields[9] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, Medicine obj) {
    writer.writeByte(22);
    writer.writeByte(0);
    writer.write(obj.id);
    writer.writeByte(1);
    writer.write(obj.name);
    writer.writeByte(2);
    writer.write(obj.sku);
    writer.writeByte(3);
    writer.write(obj.quantity);
    writer.writeByte(4);
    writer.write(obj.reorderThreshold);
    writer.writeByte(5);
    writer.write(obj.unit);
    writer.writeByte(6);
    writer.write(obj.expiryDate);
    writer.writeByte(7);
    writer.write(obj.supplier);
    writer.writeByte(8);
    writer.write(obj.notes);
    writer.writeByte(9);
    writer.write(obj.lastUpdated);
    writer.writeByte(10);
    writer.write(obj.barcode);
    writer.writeByte(11);
    writer.write(obj.price);
    writer.writeByte(12);
    writer.write(obj.createdAt);
    writer.writeByte(13);
    writer.write(obj.category);
    writer.writeByte(14);
    writer.write(obj.imageUrl);
    writer.writeByte(15);
    writer.write(obj.availableOnline);
    writer.writeByte(16);
    writer.write(obj.location);
    writer.writeByte(17);
    writer.write(obj.description);
    writer.writeByte(18);
    writer.write(obj.benefits);
    writer.writeByte(19);
    writer.write(obj.dosageForm);
    writer.writeByte(20);
    writer.write(obj.manufacturer);
    writer.writeByte(21);
    writer.write(obj.lastRestockDate);
  }
}
