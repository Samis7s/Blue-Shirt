import 'package:flutter/material.dart';

import '../widgets/app_navigation_drawer.dart';

class BlueStorePage extends StatelessWidget {
  const BlueStorePage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppNavigationDrawer(),
      appBar: AppBar(
        leading: const AppHeaderButton(),
        title: const Text('Blue Store'),
      ),
      body: const Center(child: Text('صفحة Blue Store')),
    );
  }
}
