import 'package:flutter/material.dart';

class StorePage extends StatelessWidget {
  const StorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المتجر'), centerTitle: true),
      body: const Center(child: Text('صفحة المتجر', style: TextStyle(fontSize: 22))),
    );
  }
}
