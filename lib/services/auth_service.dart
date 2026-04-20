import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:path_provider/path_provider.dart';

import '../models/farmer.dart';
import '../models/user_account.dart';
import 'farmer_service.dart';

class AuthService {
  static Future<File> _getUserFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/user_account.json');
  }

  static Future<File> _getSessionFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/session.json');
  }

  static Future<void> register(UserAccount account) async {
    final file = await _getUserFile();
    await file.writeAsString(jsonEncode(account.toJson()));
    await _syncUserToFarmer(account);
    await setLoggedIn(true);
  }

  static Future<UserAccount?> getUser() async {
    final file = await _getUserFile();
    if (!await file.exists()) return null;

    final content = await file.readAsString();
    if (content.trim().isEmpty) return null;

    return UserAccount.fromJson(jsonDecode(content));
  }

  static Future<bool> login(String email, String password) async {
    final user = await getUser();
    if (user == null) return false;

    final ok = user.email.trim() == email.trim() &&
        user.password.trim() == password.trim();

    if (ok) {
      await _syncUserToFarmer(user);
      await setLoggedIn(true);
    }

    return ok;
  }

  static Future<void> logout() async {
    await setLoggedIn(false);
  }

  static Future<void> setLoggedIn(bool value) async {
    final file = await _getSessionFile();
    await file.writeAsString(jsonEncode({'loggedIn': value}));
  }

  static Future<bool> isLoggedIn() async {
    final file = await _getSessionFile();
    if (!await file.exists()) return false;

    final content = await file.readAsString();
    if (content.trim().isEmpty) return false;

    final data = jsonDecode(content);
    return data['loggedIn'] == true;
  }

  static Future<void> _syncUserToFarmer(UserAccount user) async {
    final existingFarmer = await FarmerService.getFarmer();

    if (existingFarmer == null) {
      final farmer = Farmer(
        farmerId: Random().nextInt(999999).toString(),
        fullName: user.fullName,
        phoneNumber: '',
        district: '',
        preferredLanguage: 'English',
        email: user.email,
        dateRegistered: user.createdAt,
      );
      await FarmerService.saveFarmer(farmer);
      return;
    }

    final updatedFarmer = Farmer(
      farmerId: existingFarmer.farmerId,
      fullName: user.fullName,
      phoneNumber: existingFarmer.phoneNumber,
      district: existingFarmer.district,
      preferredLanguage: existingFarmer.preferredLanguage,
      email: user.email,
      dateRegistered: existingFarmer.dateRegistered,
    );

    await FarmerService.updateFarmer(updatedFarmer);
  }
}