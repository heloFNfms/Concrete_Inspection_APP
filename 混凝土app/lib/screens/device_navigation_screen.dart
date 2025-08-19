import 'package:flutter/material.dart';
import 'device_list_screen.dart';
import 'device_management_screen.dart';

class DeviceNavigationScreen extends StatefulWidget {
  const DeviceNavigationScreen({super.key});

  @override
  State<DeviceNavigationScreen> createState() => _DeviceNavigationScreenState();
}

class _DeviceNavigationScreenState extends State<DeviceNavigationScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('设备列表'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF667eea), Color(0xFF764ba2)],
            ),
          ),
        ),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const DeviceManagementScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: const DeviceListScreen(),
    );
  }
}
