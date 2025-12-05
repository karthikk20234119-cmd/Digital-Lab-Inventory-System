import 'package:flutter/material.dart';

class AddAssetPage extends StatelessWidget {
  const AddAssetPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Asset'),
      ),
      body: const Center(
        child: Text('Add Asset Form'),
      ),
    );
  }
}

