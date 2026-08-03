import 'package:flutter/material.dart';

class SalariesScreen extends StatelessWidget {
  const SalariesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Salaries'),
      ),
      body: const Center(
        child: Text('Salaries Dashboard'),
      ),
    );
  }
}
