import 'package:hive/hive.dart';

// Manual Hive TypeAdapter for PharmacyInfo to avoid build_runner for now.
class PharmacyInfo {
  PharmacyInfo({
    required this.name,
    required this.address,
    required this.phone,
    this.logoPath,
  });

  final String name;
  final String address;
  final String phone;
  final String? logoPath;
}

class PharmacyInfoAdapter extends TypeAdapter<PharmacyInfo> {
  @override
  final int typeId = 5;

  @override
  PharmacyInfo read(BinaryReader reader) {
    final name = reader.readString();
    final address = reader.readString();
    final phone = reader.readString();
    final hasLogo = reader.readBool();
    final logoPath = hasLogo ? reader.readString() : null;
    return PharmacyInfo(
        name: name, address: address, phone: phone, logoPath: logoPath);
  }

  @override
  void write(BinaryWriter writer, PharmacyInfo obj) {
    writer.writeString(obj.name);
    writer.writeString(obj.address);
    writer.writeString(obj.phone);
    if (obj.logoPath != null) {
      writer.writeBool(true);
      writer.writeString(obj.logoPath!);
    } else {
      writer.writeBool(false);
    }
  }
}
