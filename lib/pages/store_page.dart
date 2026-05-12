import 'package:flutter/material.dart';

import '../widgets/app_navigation_drawer.dart';

class StorePage extends StatelessWidget {
  const StorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppNavigationDrawer(),
      appBar: AppBar(
        leading: const AppHeaderButton(),
        title: const Text('المتجر'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text('صفحة المتجر', style: TextStyle(fontSize: 22)),
      ),
    );
  }
}
