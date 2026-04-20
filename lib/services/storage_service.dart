import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/detection.dart';

class StorageService {
  static Future<File> _getFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/history.json');
  }

  static Future<List<Detection>> loadHistory() async {
    try {
      final file = await _getFile();

      if (!await file.exists()) return [];

      final content = await file.readAsString();
      if (content.trim().isEmpty) return [];

      final List<dynamic> data = jsonDecode(content);
      return data.map((e) => Detection.fromMap(e)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<void> saveDetection(Detection detection) async {
    final file = await _getFile();

    final history = await loadHistory();
    history.insert(0, detection);

    final jsonList = history.map((e) => e.toMap()).toList();
    await file.writeAsString(jsonEncode(jsonList));
  }
}