import 'package:flutter/material.dart';
import 'config/app_config.dart';
import 'utils/logger.dart';

void main() {
  AppLogger.info('Initializing ${AppConfig.appName} v${AppConfig.appVersion}');
  runApp(const CeramicsApp());
}

class CeramicsApp extends StatelessWidget {
  const CeramicsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

/// Placeholder Home Screen
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ceramics App'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Welcome to Ceramics Shop Management',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'Version ${AppConfig.appVersion}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => _showDevInfo(context),
              icon: const Icon(Icons.info),
              label: const Text('App Configuration'),
            ),
          ],
        ),
      ),
    );
  }

  void _showDevInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('App Configuration'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _infoPair('App Name:', AppConfig.appName),
              _infoPair('Version:', AppConfig.appVersion),
              _infoPair('API Base URL:', AppConfig.apiBaseUrl),
              _infoPair('API Version:', AppConfig.apiVersion),
              _infoPair('Full API URL:', AppConfig.fullApiUrl),
              _infoPair('Default Page Size:', '${AppConfig.defaultPageSize}'),
              const SizedBox(height: 16),
              const Text(
                'Stage 1 - Setup Complete! ✅\n\n'
                'Next: Stage 2 - API Integration\n'
                '- Create data models\n'
                '- Implement API services\n'
                '- Test API connections',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _infoPair(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
