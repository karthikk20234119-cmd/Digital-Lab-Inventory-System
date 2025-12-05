import 'package:flutter/material.dart';

class ChemicalDetailPage extends StatelessWidget {
  final String chemicalId;
  
  const ChemicalDetailPage({super.key, required this.chemicalId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chemical Details'),
      ),
      body: Center(
        child: Text('Chemical Detail for ID: $chemicalId'),
      ),
    );
  }
}

