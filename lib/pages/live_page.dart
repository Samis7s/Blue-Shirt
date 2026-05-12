import 'package:flutter/material.dart';

import '../widgets/app_navigation_drawer.dart';

class LivePage extends StatelessWidget {
  const LivePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppNavigationDrawer(),
      appBar: AppBar(
        leading: const AppHeaderButton(),
        title: const Text('البث المباشر'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text('صفحة البث المباشر', style: TextStyle(fontSize: 22)),
      ),
    );
  }
}
