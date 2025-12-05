import 'package:flutter/material.dart';

class MaintenanceSchedulePage extends StatelessWidget {
  const MaintenanceSchedulePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Maintenance Schedule'),
      ),
      body: const Center(
        child: Text('Maintenance Schedule Calendar'),
      ),
    );
  }
}

