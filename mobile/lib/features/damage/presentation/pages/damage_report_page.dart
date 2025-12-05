import 'package:flutter/material.dart';

class DamageReportPage extends StatelessWidget {
  const DamageReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Damage Report'),
      ),
      body: const Center(
        child: Text('Damage Report Form'),
      ),
    );
  }
}

