
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/detection.dart';
import '../services/dataset_service.dart';
import '../services/farmer_service.dart';
import '../services/storage_service.dart';
import '../services/yolo_service.dart';

class ResultScreen extends StatefulWidget {
  final String imagePath;
  final String farmId;

  const ResultScreen({
    super.key,
    required this.imagePath,
    required this.farmId,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  final YoloService _yoloService = YoloService();

  bool _loading = true;
  String pestName = '';
  double confidence = 0.0;
  Map<String, dynamic>? recommendation;
  Map<String, dynamic>? detectedBox;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _runDetection();
  }

  Future<void> _runDetection() async {
    try {
      await _yoloService.loadModel();

      final result = await _yoloService.detect(widget.imagePath);

      pestName = result['label'] as String;
      confidence = (result['confidence'] as num).toDouble();
      detectedBox = result['box'] as Map<String, dynamic>?;

      final raw = await rootBundle.loadString(
        'assets/data/pest_recommendations.json',
      );
      final data = jsonDecode(raw) as Map<String, dynamic>;
      recommendation = data[pestName] as Map<String, dynamic>?;

      final farmer = await FarmerService.getFarmer();

      await StorageService.saveDetection(
        Detection(
          detectionId: Random().nextInt(999999).toString(),
          farmerId: farmer?.farmerId ?? '',
          farmId: widget.farmId,
          pest: pestName,
          confidence: confidence,
          imagePath: widget.imagePath,
          date: DateTime.now(),
        ),
      );

      if (!mounted) return;
      setState(() {
        _loading = false;
      });
    } catch (e, st) {
      if (!mounted) return;
      setState(() {
        errorMessage = '$e\n\n$st';
        _loading = false;
      });
    }
  }

  Widget _buildDetectionPreview() {
    const imageHeight = 240.0;

    if (detectedBox == null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.file(
          File(widget.imagePath),
          height: imageHeight,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final imageWidth = constraints.maxWidth;

        final x = ((detectedBox!['x'] as num?) ?? 0).toDouble();
        final y = ((detectedBox!['y'] as num?) ?? 0).toDouble();
        final w = ((detectedBox!['w'] as num?) ?? 0).toDouble();
        final h = ((detectedBox!['h'] as num?) ?? 0).toDouble();

        final left = (x - w / 2) * imageWidth;
        final top = (y - h / 2) * imageHeight;
        final boxWidth = w * imageWidth;
        final boxHeight = h * imageHeight;

        return ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              Image.file(
                File(widget.imagePath),
                height: imageHeight,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
              Positioned(
                left: left.clamp(0.0, imageWidth - 1),
                top: top.clamp(0.0, imageHeight - 1),
                child: Container(
                  width: boxWidth.clamp(0.0, imageWidth),
                  height: boxHeight.clamp(0.0, imageHeight),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Colors.lightBlue,
                      width: 3,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: left.clamp(0.0, imageWidth - 120),
                top: (top - 28).clamp(0.0, imageHeight - 24),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  color: Colors.lightBlue,
                  child: Text(
                    '${pestName.replaceAll('_', ' ')} ${(confidence * 100).toStringAsFixed(1)}%',
                    style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _saveToDataset() async {
    try {
      await DatasetService.saveToDataset(
        imagePath: widget.imagePath,
        predictedLabel: pestName,
        confidence: confidence,
        box: detectedBox,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saved to dataset')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save dataset item: $e')),
      );
    }
  }

  @override
  void dispose() {
    _yoloService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLowConfidence = confidence < 0.7;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detection Result'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'Detection failed:\n$errorMessage',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildDetectionPreview(),
                      const SizedBox(height: 20),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Pest Detected',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                pestName.replaceAll('_', ' ').toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Confidence: ${(confidence * 100).toStringAsFixed(1)}%',
                              ),
                              const SizedBox(height: 4),
                              Text('Farm ID: ${widget.farmId}'),
                              if (isLowConfidence) ...[
                                const SizedBox(height: 8),
                                const Text(
                                  'Low confidence. Please retake image.',
                                  style: TextStyle(
                                    color: Colors.orange,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                              if (detectedBox != null) ...[
                                const SizedBox(height: 12),
                                Text(
                                  'Detected location: '
                                  'x=${((detectedBox!['x'] as num?) ?? 0).toStringAsFixed(3)}, '
                                  'y=${((detectedBox!['y'] as num?) ?? 0).toStringAsFixed(3)}',
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (recommendation != null)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Risk Level: ${recommendation!['riskLevel']}'),
                                const SizedBox(height: 12),
                                const Text(
                                  'Immediate Action',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                Text(recommendation!['immediateAction']),
                                const SizedBox(height: 12),
                                const Text(
                                  'Preventive Measures',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                Text(recommendation!['preventiveMeasures']),
                              ],
                            ),
                          ),
                        )
                      else
                        const Card(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Text('No recommendation available'),
                          ),
                        ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _saveToDataset,
                        child: const Text('Save to Dataset'),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: const Text('Retake Image'),
                      ),
                    ],
                  ),
                ),
    );
  }
}