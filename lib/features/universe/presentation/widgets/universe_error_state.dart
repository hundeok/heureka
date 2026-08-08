import 'package:flutter/material.dart';

import '../../../../app/theme/universe_theme.dart';

class UniverseErrorState extends StatelessWidget {
  const UniverseErrorState({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              color: HeurekaTokens.inkSoft,
              size: 38,
            ),
            const SizedBox(height: 18),
            const Text(
              'The sky went quiet.',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            const Text(
              'We could not gather your thoughts. Try opening the sky again.',
              textAlign: TextAlign.center,
              style: TextStyle(color: HeurekaTokens.inkSoft, height: 1.45),
            ),
            const SizedBox(height: 16),
            TextButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    ),
  );
}
