import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'pages/home_page.dart';
import 'supabase_options.dart';
import 'widgets/app_page_route.dart';
import 'widgets/root_navigation.dart';
import 'widgets/web_top_nav_bar.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: SupabaseOptions.url,
    anonKey: SupabaseOptions.publishableKey,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: rootNavigatorKey,
      scaffoldMessengerKey: rootScaffoldMessengerKey,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: BluePageTransitionsBuilder(),
            TargetPlatform.iOS: BluePageTransitionsBuilder(),
            TargetPlatform.macOS: BluePageTransitionsBuilder(),
            TargetPlatform.windows: BluePageTransitionsBuilder(),
            TargetPlatform.linux: BluePageTransitionsBuilder(),
          },
        ),
      ),
      builder: (context, child) {
        return WebTopNavShell(child: child ?? const SizedBox.shrink());
      },
      home: const HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}
