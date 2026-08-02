import 'package:flutter/material.dart';

class LoanPage extends StatelessWidget {
  const LoanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
      ),
      body: const Center(
        child: Text(
          'Loan Management',
          style: TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}