import 'dart:math';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../models/farm.dart';
import '../services/farmer_service.dart';

class FarmScreen extends StatefulWidget {
  const FarmScreen({super.key});

  @override
  State<FarmScreen> createState() => _FarmScreenState();
}

class _FarmScreenState extends State<FarmScreen> {
  final _formKey = GlobalKey<FormState>();

  final nameCtrl = TextEditingController();
  final locationCtrl = TextEditingController();
  final gpsCtrl = TextEditingController();
  final sizeCtrl = TextEditingController();
  final varietyCtrl = TextEditingController();

  bool _loading = false;

  Future<void> _getLocation() async {
    try {
      setState(() => _loading = true);

      final position = await Geolocator.getCurrentPosition();

      gpsCtrl.text =
          '${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}';
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Location error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _saveFarm() async {
    if (!_formKey.currentState!.validate()) return;

    final farmer = await FarmerService.getFarmer();
    if (farmer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Create farmer profile first')),
      );
      return;
    }

    final farm = Farm(
      farmId: Random().nextInt(999999).toString(),
      farmerId: farmer.farmerId,
      farmName: nameCtrl.text.trim(),
      locationDescription: locationCtrl.text.trim(),
      gpsCoordinates: gpsCtrl.text.trim(),
      fieldSize: double.tryParse(sizeCtrl.text.trim()) ?? 0,
      maizeVariety: varietyCtrl.text.trim(),
      plantingDate: DateTime.now().toIso8601String(),
    );

    await FarmerService.addFarm(farm);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Farm saved')),
    );
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    locationCtrl.dispose();
    gpsCtrl.dispose();
    sizeCtrl.dispose();
    varietyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Farm')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Farm Name'),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Enter farm name' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: locationCtrl,
                decoration: const InputDecoration(labelText: 'Location'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: gpsCtrl,
                decoration: const InputDecoration(labelText: 'GPS Coordinates'),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loading ? null : _getLocation,
                child: Text(_loading ? 'Getting GPS...' : 'Use GPS'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: sizeCtrl,
                decoration: const InputDecoration(labelText: 'Field Size'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: varietyCtrl,
                decoration: const InputDecoration(labelText: 'Maize Variety'),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saveFarm,
                child: const Text('Save Farm'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}