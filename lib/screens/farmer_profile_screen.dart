import 'package:flutter/material.dart';

import '../models/farmer.dart';
import '../services/farmer_service.dart';

class FarmerProfileScreen extends StatefulWidget {
  const FarmerProfileScreen({super.key});

  @override
  State<FarmerProfileScreen> createState() => _FarmerProfileScreenState();
}

class _FarmerProfileScreenState extends State<FarmerProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final nameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final districtCtrl = TextEditingController();
  final languageCtrl = TextEditingController();
  final emailCtrl = TextEditingController();

  Farmer? currentFarmer;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadFarmer();
  }

  Future<void> _loadFarmer() async {
    final farmer = await FarmerService.getFarmer();

    if (farmer != null) {
      currentFarmer = farmer;
      nameCtrl.text = farmer.fullName;
      phoneCtrl.text = farmer.phoneNumber;
      districtCtrl.text = farmer.district;
      languageCtrl.text = farmer.preferredLanguage;
      emailCtrl.text = farmer.email;
    }

    if (!mounted) return;
    setState(() {
      _loading = false;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (currentFarmer == null) return;

    final updated = Farmer(
      farmerId: currentFarmer!.farmerId,
      fullName: nameCtrl.text.trim(),
      phoneNumber: phoneCtrl.text.trim(),
      district: districtCtrl.text.trim(),
      preferredLanguage: languageCtrl.text.trim(),
      email: emailCtrl.text.trim(),
      dateRegistered: currentFarmer!.dateRegistered,
    );

    await FarmerService.updateFarmer(updated);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Farmer profile updated')),
    );
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    phoneCtrl.dispose();
    districtCtrl.dispose();
    languageCtrl.dispose();
    emailCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Farmer Profile'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    TextFormField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Full Name',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? 'Enter full name'
                              : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: emailCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: phoneCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Phone Number',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: districtCtrl,
                      decoration: const InputDecoration(
                        labelText: 'District',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: languageCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Preferred Language',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _save,
                      child: const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('Save Farmer Profile'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}