import 'package:flutter/material.dart';

import '../widgets/app_navigation_drawer.dart';

class BroadcastPage extends StatelessWidget {
  const BroadcastPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppNavigationDrawer(),
      appBar: AppBar(
        leading: const AppHeaderButton(),
        title: const Text('البث'),
      ),
      body: const Center(child: Text('صفحة البث')),
    );
  }
}
