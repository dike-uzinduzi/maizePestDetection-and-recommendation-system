import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class DatasetScreen extends StatefulWidget {
  const DatasetScreen({super.key});

  @override
  State<DatasetScreen> createState() => _DatasetScreenState();
}

class _DatasetScreenState extends State<DatasetScreen> {
  bool _loading = true;
  String _datasetPath = '';
  String _metadataPath = '';
  int _imageCount = 0;
  List<Map<String, dynamic>> _entries = [];

  final List<String> _allowedLabels = [
    'unverified',
    'aphids',
    'grasshopper',
    'armyworm',
    'beetlex',
    'unknown',
  ];

  @override
  void initState() {
    super.initState();
    _loadDatasetInfo();
  }

  Future<File> _metadataFile() async {
    final docsDir = await getApplicationDocumentsDirectory();
    return File(p.join(docsDir.path, 'dataset', 'metadata.json'));
  }

  Future<void> _loadDatasetInfo() async {
    try {
      final docsDir = await getApplicationDocumentsDirectory();
      final datasetDir = Directory(p.join(docsDir.path, 'dataset', 'unverified'));
      final metadataFile = File(p.join(docsDir.path, 'dataset', 'metadata.json'));

      int imageCount = 0;
      if (await datasetDir.exists()) {
        final files = datasetDir
            .listSync()
            .whereType<File>()
            .where((f) {
              final ext = p.extension(f.path).toLowerCase();
              return ['.jpg', '.jpeg', '.png', '.webp'].contains(ext);
            })
            .toList();
        imageCount = files.length;
      }

      List<Map<String, dynamic>> entries = [];
      if (await metadataFile.exists()) {
        final content = await metadataFile.readAsString();
        if (content.trim().isNotEmpty) {
          final raw = jsonDecode(content) as List<dynamic>;
          entries = raw
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }
      }

      if (!mounted) return;
      setState(() {
        _datasetPath = datasetDir.path;
        _metadataPath = metadataFile.path;
        _imageCount = imageCount;
        _entries = entries;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load dataset info: $e')),
      );
    }
  }

  Future<void> _saveMetadata() async {
    final file = await _metadataFile();
    await file.writeAsString(jsonEncode(_entries));
  }

  Future<void> _updateFinalLabel(int index, String newLabel) async {
    try {
      setState(() {
        _entries[index]['finalLabel'] = newLabel;
      });

      await _saveMetadata();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Label updated')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update label: $e')),
      );
    }
  }

  Future<void> _showExportInstructions() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final baseDatasetDir = Directory(p.join(docsDir.path, 'dataset'));

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Export Dataset'),
          content: SingleChildScrollView(
            child: SelectableText(
              'Your dataset is stored here on the device:\n\n'
              '${baseDatasetDir.path}\n\n'
              'Important files:\n'
              '• Images folder: $_datasetPath\n'
              '• Metadata file: $_metadataPath\n\n'
              'To export it, copy the whole "dataset" folder from device storage to your laptop.\n\n'
              'If you are using a real Android phone:\n'
              '1. Connect the phone with USB\n'
              '2. Enable File Transfer mode\n'
              '3. Browse Android app files\n'
              '4. Copy the dataset folder\n\n'
              'If you are using an emulator:\n'
              '1. Open Device File Explorer in Android Studio\n'
              '2. Navigate to the app documents directory\n'
              '3. Copy the dataset folder or metadata.json\n\n'
              'This dataset can then be reviewed and used for retraining.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEntryCard(Map<String, dynamic> item, int index) {
    final imagePath = (item['savedPath'] ?? '') as String;
    final predictedLabel = (item['predictedLabel'] ?? 'unknown') as String;
    final finalLabel = (item['finalLabel'] ?? 'unverified') as String;
    final confidence = ((item['confidence'] ?? 0) as num).toDouble();
    final timestamp = (item['timestamp'] ?? '') as String;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: imagePath.isNotEmpty
                      ? Image.file(
                          File(imagePath),
                          width: 64,
                          height: 64,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const Icon(Icons.image_not_supported, size: 48),
                        )
                      : const Icon(Icons.image_not_supported, size: 48),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        predictedLabel.replaceAll('_', ' ').toUpperCase(),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Confidence: ${(confidence * 100).toStringAsFixed(1)}%',
                      ),
                      const SizedBox(height: 4),
                      Text('Time: $timestamp'),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text(
                  'Correct label:',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _allowedLabels.contains(finalLabel)
                        ? finalLabel
                        : 'unverified',
                    items: _allowedLabels.map((label) {
                      return DropdownMenuItem<String>(
                        value: label,
                        child: Text(label.replaceAll('_', ' ')),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      _updateFinalLabel(index, value);
                    },
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final baseCount = _entries.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dataset Export'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadDatasetInfo,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Dataset Summary',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text('Saved images: $_imageCount'),
                          Text('Metadata entries: $baseCount'),
                          const SizedBox(height: 12),
                          const Text(
                            'Dataset folder path:',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          SelectableText(_datasetPath.isEmpty ? 'Not found' : _datasetPath),
                          const SizedBox(height: 12),
                          const Text(
                            'Metadata file path:',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          SelectableText(_metadataPath.isEmpty ? 'Not found' : _metadataPath),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _showExportInstructions,
                    child: const Text('Show Export Instructions'),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Saved Dataset Items',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_entries.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('No dataset items saved yet.'),
                      ),
                    )
                  else
                    ...List.generate(
                      _entries.length,
                      (index) => _buildEntryCard(_entries[index], index),
                    ),
                ],
              ),
            ),
    );
  }
}