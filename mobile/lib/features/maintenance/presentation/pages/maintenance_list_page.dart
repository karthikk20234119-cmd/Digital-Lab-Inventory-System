import 'package:flutter/material.dart';

class MaintenanceListPage extends StatelessWidget {
  const MaintenanceListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Maintenance'),
      ),
      body: const Center(
        child: Text('Maintenance Logs'),
      ),
    );
  }
}

