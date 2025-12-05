import 'package:flutter/material.dart';

class ChemicalListPage extends StatelessWidget {
  const ChemicalListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chemicals'),
      ),
      body: const Center(
        child: Text('Chemical Inventory List'),
      ),
    );
  }
}

