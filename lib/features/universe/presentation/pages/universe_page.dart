import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/universe_canvas.dart';

class UniversePage extends StatelessWidget {
  const UniversePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: const UniverseCanvas(),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.white.withValues(alpha: 0.9),
        onPressed: () => context.push('/constellation'),
        child: const Icon(Icons.auto_awesome, color: Colors.blue),
      ),
    );
  }
}
