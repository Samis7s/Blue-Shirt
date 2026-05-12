import 'package:flutter/material.dart';

import '../widgets/app_navigation_drawer.dart';

class BlueStockPage extends StatelessWidget {
  const BlueStockPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppNavigationDrawer(),
      appBar: AppBar(
        leading: const AppHeaderButton(),
        title: const Text('Blue Stock'),
      ),
      body: const Center(child: Text('صفحة Blue Stock')),
    );
  }
}
