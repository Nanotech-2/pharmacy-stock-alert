import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/user_profile.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthProvider with ChangeNotifier {
  static const _authBox = 'auth_box';
  static const _profileKey = 'user_profile';
  static const _signedInKey = 'signed_in';

  bool _signedIn = false;
  UserProfile _profile = UserProfile.empty();

  bool get signedIn => _signedIn;
  UserProfile get profile => _profile;

  AuthProvider() {
    _loadAuthState();
  }

  Future<void> _loadAuthState() async {
    final box = await Hive.openBox(_authBox);
    _signedIn = box.get(_signedInKey, defaultValue: false) as bool;
    final profileData = box.get(_profileKey) as Map<String, dynamic>?;
    if (profileData != null) {
      _profile = UserProfile.fromJson(profileData);
    }
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    final box = await Hive.openBox(_authBox);
    await box.put(_signedInKey, true);
    _signedIn = true;
    if (_profile.email == 'user@example.com') {
      _profile = UserProfile(
        name: 'Pharmacist',
        email: email,
        phone: '+233 24 000 0000',
        pharmacyName: 'Accra Central Pharmacy',
      );
    }
    await box.put(_profileKey, _profile.toJson());
    notifyListeners();
  }

  Future<void> signInAsGuest() async {
    final box = await Hive.openBox(_authBox);
    await box.put(_signedInKey, true);
    _signedIn = true;
    _profile = const UserProfile(
      name: 'Guest Pharmacist',
      email: 'guest@pharma.com',
      phone: '+233 24 000 0000',
      pharmacyName: 'Guest Pharmacy',
    );
    await box.put(_profileKey, _profile.toJson());
    notifyListeners();
  }

  Future<void> signOut() async {
    final box = await Hive.openBox(_authBox);
    await box.put(_signedInKey, false);
    _signedIn = false;
    notifyListeners();
  }

  Future<void> updateProfile(UserProfile profile) async {
    final box = await Hive.openBox(_authBox);
    _profile = profile;
    await box.put(_profileKey, profile.toJson());
    notifyListeners();
  }
}

final authChangeNotifierProvider =
    ChangeNotifierProvider<AuthProvider>((ref) => AuthProvider());
