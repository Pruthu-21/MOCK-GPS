import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/location_provider.dart';
import '../services/mock_location_service.dart';

class MockLocationSetupScreen extends StatelessWidget {
  const MockLocationSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Setup Mock Location'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.developer_mode, size: 80, color: Colors.teal),
            const SizedBox(height: 24),
            const Text(
              'Android requires you to select this app as the "Mock Location App" before it can provide saved locations to other apps.',
              style: TextStyle(fontSize: 22, height: 1.5),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            const Text(
              '1. Open Developer Options\n'
              '2. Find "Select mock location app"\n'
              '3. Select "Mock GPS"\n'
              '4. Return to this app',
              style: TextStyle(fontSize: 20, height: 1.8),
            ),
            const SizedBox(height: 48),
            ElevatedButton(
              onPressed: () async {
                try {
                  await MockLocationService.openDeveloperOptions();
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
                }
              },
              child: const Text('OPEN DEVELOPER OPTIONS', style: TextStyle(fontSize: 20)),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                final provider = context.read<LocationProvider>();
                await provider.checkMockSetup();
                if (provider.isDeveloperOptionsSetup && context.mounted) {
                  Navigator.pop(context);
                } else if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Mock location is still not enabled for this app.'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal.shade100,
                foregroundColor: Colors.teal.shade900,
              ),
              child: const Text('I HAVE DONE THIS', style: TextStyle(fontSize: 20)),
            ),
          ],
        ),
      ),
    );
  }
}
