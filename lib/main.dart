import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/router/app_router.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  runApp(
    const ProviderScope(
      child: HeurekaApp(),
    ),
  );
}

class HeurekaApp extends StatelessWidget {
  const HeurekaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'HEUREKA',
      theme: ThemeData(
        useMaterial3: true,

      ),
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
