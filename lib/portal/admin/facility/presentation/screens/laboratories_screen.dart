import 'package:flutter/material.dart';

class LaboratoriesScreen extends StatelessWidget {
  const LaboratoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Laboratories'),
      ),
      body: const Center(
        child: Text('Laboratories Dashboard'),
      ),
    );
  }
}
