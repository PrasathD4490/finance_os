import 'package:flutter/material.dart';

class SyncPage extends StatelessWidget {
  const SyncPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cloud Sync')),
      body: const Center(
        child: Text('Cloud Synchronization', style: TextStyle(fontSize: 22)),
      ),
    );
  }
}
