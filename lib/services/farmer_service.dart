import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/farm.dart';
import '../models/farmer.dart';

class FarmerService {
  static Future<File> _getFarmerFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/farmer.json');
  }

  static Future<File> _getFarmFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/farms.json');
  }

  static Future<void> saveFarmer(Farmer farmer) async {
    final file = await _getFarmerFile();
    await file.writeAsString(jsonEncode(farmer.toJson()));
  }

  static Future<Farmer?> getFarmer() async {
    final file = await _getFarmerFile();
    if (!await file.exists()) return null;

    final content = await file.readAsString();
    if (content.trim().isEmpty) return null;

    return Farmer.fromJson(jsonDecode(content));
  }

  static Future<void> updateFarmer(Farmer farmer) async {
    await saveFarmer(farmer);
  }

  static Future<List<Farm>> getFarms() async {
    final file = await _getFarmFile();
    if (!await file.exists()) return [];

    final content = await file.readAsString();
    if (content.trim().isEmpty) return [];

    final List<dynamic> data = jsonDecode(content);
    return data.map((e) => Farm.fromJson(e)).toList();
  }

  static Future<void> addFarm(Farm farm) async {
    final farms = await getFarms();
    farms.add(farm);

    final file = await _getFarmFile();
    await file.writeAsString(
      jsonEncode(farms.map((e) => e.toJson()).toList()),
    );
  }
}