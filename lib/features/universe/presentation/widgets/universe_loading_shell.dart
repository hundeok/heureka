import 'package:flutter/material.dart';

class UniverseLoadingShell extends StatelessWidget {
  const UniverseLoadingShell({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(
        color: Colors.white54,
        strokeWidth: 2.0,
      ),
    );
  }
}
