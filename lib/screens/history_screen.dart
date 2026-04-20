import 'dart:io';

import 'package:flutter/material.dart';

import '../models/detection.dart';
import '../models/farm.dart';
import '../services/farmer_service.dart';
import '../services/storage_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Detection> history = [];
  List<Farm> farms = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await StorageService.loadHistory();
    final farmData = await FarmerService.getFarms();

    setState(() {
      history = data;
      farms = farmData;
      loading = false;
    });
  }

  String _getFarmName(String farmId) {
    try {
      return farms.firstWhere((f) => f.farmId == farmId).farmName;
    } catch (e) {
      return 'Unknown Farm';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detection History'),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : history.isEmpty
              ? const Center(child: Text('No history yet'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: history.length,
                  itemBuilder: (context, index) {
                    final item = history[index];

                    final farmName = _getFarmName(item.farmId);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(item.imagePath),
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const CircleAvatar(
                                child: Icon(Icons.bug_report),
                              );
                            },
                          ),
                        ),
                        title: Text(
                          item.pest.replaceAll('_', ' ').toUpperCase(),
                        ),
                        subtitle: Text(
                          'Farm: $farmName\n'
                          'Confidence: ${(item.confidence * 100).toStringAsFixed(1)}%\n'
                          'Date: ${item.date.toLocal()}',
                        ),
                        isThreeLine: true,
                      ),
                    );
                  },
                ),
    );
  }
}