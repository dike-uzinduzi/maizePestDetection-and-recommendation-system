import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class DatasetService {
  static Future<Directory> _datasetDir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(base.path, 'dataset', 'unverified'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  static Future<File> _metadataFile() async {
    final base = await getApplicationDocumentsDirectory();
    final file = File(p.join(base.path, 'dataset', 'metadata.json'));
    if (!await file.exists()) {
      await file.create(recursive: true);
      await file.writeAsString('[]');
    }
    return file;
  }

  static Future<void> saveToDataset({
    required String imagePath,
    required String predictedLabel,
    required double confidence,
    Map<String, dynamic>? box,
  }) async {
    final datasetDir = await _datasetDir();
    final metadataFile = await _metadataFile();

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final ext = p.extension(imagePath).isEmpty ? '.jpg' : p.extension(imagePath);
    final newName = 'scan_$timestamp$ext';
    final copiedPath = p.join(datasetDir.path, newName);

    await File(imagePath).copy(copiedPath);

    final content = await metadataFile.readAsString();
    final List<dynamic> existing = jsonDecode(content) as List<dynamic>;

    existing.add({
      'imageName': newName,
      'savedPath': copiedPath,
      'predictedLabel': predictedLabel,
      'finalLabel': 'unverified',
      'confidence': confidence,
      'timestamp': DateTime.now().toIso8601String(),
      'box': box,
    });

    await metadataFile.writeAsString(jsonEncode(existing));
  }
}