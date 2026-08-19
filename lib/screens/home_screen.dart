import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/location_provider.dart';
import '../models/saved_location.dart';
import 'add_location_screen.dart';
import 'mock_location_setup_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LocationProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Locations', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, size: 32),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const MockLocationSetupScreen()));
            },
          )
        ],
      ),
      body: Column(
        children: [
          if (!provider.isDeveloperOptionsSetup)
            Container(
              color: Colors.red.shade100,
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.warning, color: Colors.red, size: 32),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'Setup required! Mock location is not enabled in Developer Options.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.red.shade900),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const MockLocationSetupScreen()));
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    child: const Text('SETUP'),
                  )
                ],
              ),
            ),
          Expanded(
            child: provider.locations.isEmpty
                ? const Center(
                    child: Text(
                      'No locations saved yet.\nTap "Add Location" to start.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 20, color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.locations.length,
                    itemBuilder: (context, index) {
                      final location = provider.locations[index];
                      final isSelected = provider.activeMockLocation?.id == location.id;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        elevation: isSelected ? 8 : 2,
                        color: isSelected ? Colors.teal.shade50 : null,
                        shape: RoundedRectangleBorder(
                          side: isSelected ? const BorderSide(color: Colors.teal, width: 2) : BorderSide.none,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: InkWell(
                          onTap: () {
                            if (!provider.isMocking || !isSelected) {
                              provider.startMocking(location).catchError((e) {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
                              });
                            }
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Icon(Icons.location_on, size: 48, color: isSelected ? Colors.teal : Colors.grey),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(location.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 4),
                                      Text(
                                        location.address ?? '${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)}',
                                        style: const TextStyle(fontSize: 16, color: Colors.black54),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, size: 32, color: Colors.redAccent),
                                  onPressed: () => _confirmDelete(context, provider, location),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          if (provider.isMocking)
            Container(
              color: Colors.teal.shade100,
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Text(
                    'LOCATION OVERRIDE ACTIVE',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.teal),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Current: ${provider.activeMockLocation?.name}',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 24),
                      ),
                      onPressed: () => provider.stopMocking(),
                      child: const Text('TURN OFF LOCATION', style: TextStyle(fontSize: 24)),
                    ),
                  ),
                ],
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                  ),
                  icon: const Icon(Icons.add, size: 32),
                  label: const Text('ADD NEW LOCATION', style: TextStyle(fontSize: 22)),
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const AddLocationScreen()));
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, LocationProvider provider, SavedLocation location) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Location?', style: TextStyle(fontSize: 24)),
        content: Text('Are you sure you want to delete ${location.name}?', style: const TextStyle(fontSize: 18)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL', style: TextStyle(fontSize: 20)),
          ),
          TextButton(
            onPressed: () {
              provider.deleteLocation(location.id!);
              Navigator.pop(context);
            },
            child: const Text('DELETE', style: TextStyle(fontSize: 20, color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
