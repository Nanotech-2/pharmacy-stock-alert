class UserProfile {
  final String name;
  final String email;
  final String phone;
  final String pharmacyName;

  const UserProfile({
    required this.name,
    required this.email,
    required this.phone,
    required this.pharmacyName,
  });

  factory UserProfile.empty() => const UserProfile(
        name: 'Pharmacist',
        email: 'user@example.com',
        phone: '+233000000000',
        pharmacyName: 'My Pharmacy',
      );

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: json['name'] as String? ?? 'Pharmacist',
      email: json['email'] as String? ?? 'user@example.com',
      phone: json['phone'] as String? ?? '+233000000000',
      pharmacyName: json['pharmacyName'] as String? ?? 'My Pharmacy',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'pharmacyName': pharmacyName,
    };
  }
}
