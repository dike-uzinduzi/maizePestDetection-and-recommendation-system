import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/detection.dart';
import '../models/farm.dart';
import '../models/farmer.dart';
import '../services/auth_service.dart';
import '../services/farmer_service.dart';
import '../services/storage_service.dart';
import 'dataset_screen.dart';
import 'farm_screen.dart';
import 'farmer_profile_screen.dart';
import 'history_screen.dart';
import 'login_screen.dart';
import 'result_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ImagePicker _picker = ImagePicker();

  Farmer? _activeFarmer;
  List<Farm> _farms = [];
  List<Detection> _history = [];

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    final farmer = await FarmerService.getFarmer();
    final farms = await FarmerService.getFarms();
    final history = await StorageService.loadHistory();

    if (!mounted) return;
    setState(() {
      _activeFarmer = farmer;
      _farms = farms;
      _history = history;
      _loading = false;
    });
  }

  Future<String?> _selectFarm() async {
    final farms = await FarmerService.getFarms();

    if (farms.isEmpty) {
      if (!mounted) return null;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add a farm first')),
      );
      return null;
    }

    String? selectedFarmId = farms.first.farmId;

    if (!mounted) return null;

    return showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Select Farm'),
          content: StatefulBuilder(
            builder: (context, setDialogState) {
              return DropdownButton<String>(
                value: selectedFarmId,
                isExpanded: true,
                items: farms.map((farm) {
                  return DropdownMenuItem<String>(
                    value: farm.farmId,
                    child: Text(farm.farmName),
                  );
                }).toList(),
                onChanged: (value) {
                  setDialogState(() {
                    selectedFarmId = value;
                  });
                },
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, selectedFarmId),
              child: const Text('Continue'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _pickFromCamera() async {
    final farmId = await _selectFarm();
    if (farmId == null) return;

    final image = await _picker.pickImage(source: ImageSource.camera);
    if (!mounted || image == null) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          imagePath: image.path,
          farmId: farmId,
        ),
      ),
    );

    _loadDashboard();
  }

  Future<void> _pickFromGallery() async {
    final farmId = await _selectFarm();
    if (farmId == null) return;

    final image = await _picker.pickImage(source: ImageSource.gallery);
    if (!mounted || image == null) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          imagePath: image.path,
          farmId: farmId,
        ),
      ),
    );

    _loadDashboard();
  }

  Future<void> _openFarmerProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const FarmerProfileScreen(),
      ),
    );
    _loadDashboard();
  }

  Future<void> _openFarmScreen() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const FarmScreen(),
      ),
    );
    _loadDashboard();
  }

  Future<void> _openHistory() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const HistoryScreen(),
      ),
    );
    _loadDashboard();
  }

  Future<void> _openDataset() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const DatasetScreen(),
      ),
    );
    _loadDashboard();
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  String _getFarmName(String farmId) {
    try {
      return _farms.firstWhere((f) => f.farmId == farmId).farmName;
    } catch (_) {
      return 'Unknown Farm';
    }
  }

  Map<String, int> _buildPestCounts() {
    final Map<String, int> counts = {};
    for (final item in _history) {
      counts[item.pest] = (counts[item.pest] ?? 0) + 1;
    }
    return counts;
  }

  void _openFilteredPestHistory(String pest) {
    final filtered = _history.where((item) => item.pest == pest).toList();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _FilteredHistoryScreen(
          pest: pest,
          detections: filtered,
          getFarmName: _getFarmName,
        ),
      ),
    );
  }

  Widget _buildImageStatCard({
    required String title,
    required String value,
    required String imagePath,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        image: DecorationImage(
          image: AssetImage(imagePath),
          fit: BoxFit.cover,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            colors: [
              Colors.black.withOpacity(0.15),
              Colors.black.withOpacity(0.45),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          border: Border.all(
            color: Colors.white.withOpacity(0.20),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Spacer(),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAction(
    String title,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            children: [
              Icon(icon, color: Colors.green.shade700),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentDetections() {
    if (_history.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: const Text('No detections yet'),
      );
    }

    final recent = _history.take(3).toList();

    return Column(
      children: recent.map((item) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: Colors.green.shade50,
                child: Icon(
                  Icons.bug_report,
                  color: Colors.green.shade700,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.pest.replaceAll('_', ' ').toUpperCase(),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Farm: ${_getFarmName(item.farmId)}',
                      style: const TextStyle(color: Colors.black54),
                    ),
                    Text(
                      'Confidence: ${(item.confidence * 100).toStringAsFixed(1)}%',
                      style: const TextStyle(color: Colors.black54),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildRecentFarms() {
    if (_farms.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: const Text('No farms added yet'),
      );
    }

    final recentFarms = _farms.reversed.take(3).toList();

    return Column(
      children: recentFarms.map((farm) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: Colors.green.shade50,
                child: Icon(
                  Icons.agriculture,
                  color: Colors.green.shade700,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      farm.farmName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      farm.locationDescription.isEmpty
                          ? 'No location description'
                          : farm.locationDescription,
                      style: const TextStyle(color: Colors.black54),
                    ),
                    if (farm.maizeVariety.isNotEmpty)
                      Text(
                        'Variety: ${farm.maizeVariety}',
                        style: const TextStyle(color: Colors.black54),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPestAnalytics() {
    final pestCounts = _buildPestCounts();

    if (pestCounts.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: const Text('No pest analytics yet'),
      );
    }

    final entries = pestCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final maxCount = entries.first.value.toDouble();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: entries.map((entry) {
          final ratio = maxCount == 0 ? 0.0 : entry.value / maxCount;
          return InkWell(
            onTap: () => _openFilteredPestHistory(entry.key),
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${entry.key.replaceAll('_', ' ').toUpperCase()} (${entry.value})',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      minHeight: 10,
                      value: ratio,
                      backgroundColor: Colors.green.shade50,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Colors.green.shade600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF1F4D2E);

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/logo.png',
                width: 34,
                height: 34,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'MaizeGuard AI',
              style: TextStyle(color: primaryGreen),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout, color: primaryGreen),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadDashboard,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    _activeFarmer == null
                        ? 'Welcome'
                        : 'Welcome, ${_activeFarmer!.fullName}',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: primaryGreen,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _activeFarmer?.district.isNotEmpty == true
                        ? 'District: ${_activeFarmer!.district}'
                        : 'Smart offline pest detection dashboard',
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 24),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 1.05,
                    children: [
                      _buildImageStatCard(
                        title: 'Farms',
                        value: _farms.length.toString(),
                        imagePath: 'assets/images/stat_farms.png',
                      ),
                      _buildImageStatCard(
                        title: 'Detections',
                        value: _history.length.toString(),
                        imagePath: 'assets/images/stat_detections.png',
                      ),
                      _buildImageStatCard(
                        title: 'Farmer',
                        value: _activeFarmer == null ? '0' : '1',
                        imagePath: 'assets/images/stat_farmer.png',
                      ),
                      _buildImageStatCard(
                        title: 'Recent',
                        value: _history.take(3).length.toString(),
                        imagePath: 'assets/images/stat_recent.png',
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'Quick Actions',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: primaryGreen,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _buildQuickAction(
                        'Capture',
                        Icons.camera_alt,
                        _pickFromCamera,
                      ),
                      const SizedBox(width: 12),
                      _buildQuickAction(
                        'Gallery',
                        Icons.photo_library,
                        _pickFromGallery,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _buildQuickAction(
                        'Farmer Profile',
                        Icons.person_outline,
                        _openFarmerProfile,
                      ),
                      const SizedBox(width: 12),
                      _buildQuickAction(
                        'Add Farm',
                        Icons.add_business,
                        _openFarmScreen,
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'Pest Analytics',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: primaryGreen,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildPestAnalytics(),
                  const SizedBox(height: 28),
                  const Text(
                    'Recent Farms',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: primaryGreen,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildRecentFarms(),
                  const SizedBox(height: 28),
                  const Text(
                    'Recent Detections',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: primaryGreen,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildRecentDetections(),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _openHistory,
                          child: const Padding(
                            padding: EdgeInsets.all(16),
                            child: Text('View History'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _openDataset,
                          child: const Padding(
                            padding: EdgeInsets.all(16),
                            child: Text('Export Dataset'),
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
}

class _FilteredHistoryScreen extends StatelessWidget {
  final String pest;
  final List<Detection> detections;
  final String Function(String farmId) getFarmName;

  const _FilteredHistoryScreen({
    required this.pest,
    required this.detections,
    required this.getFarmName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(pest.replaceAll('_', ' ').toUpperCase()),
      ),
      body: detections.isEmpty
          ? const Center(child: Text('No detections found'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: detections.length,
              itemBuilder: (context, index) {
                final item = detections[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text(item.pest.replaceAll('_', ' ').toUpperCase()),
                    subtitle: Text(
                      'Farm: ${getFarmName(item.farmId)}\n'
                      'Confidence: ${(item.confidence * 100).toStringAsFixed(1)}%',
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            ),
    );
  }
}