import 'package:flutter/material.dart';

class ApprovalQueuePage extends StatelessWidget {
  const ApprovalQueuePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Approval Queue'),
      ),
      body: const Center(
        child: Text('Approval Queue - Pending requests'),
      ),
    );
  }
}

