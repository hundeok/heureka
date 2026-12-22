import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/universe_theme.dart';
import '../../../../core/l10n/sky_strings.dart';

class UniverseErrorState extends ConsumerWidget {
  const UniverseErrorState({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(skyStringsProvider);
    return Center(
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
              Text(
                strings.skyErrorTitle,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                strings.skyErrorBody,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: HeurekaTokens.inkSoft,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),
              TextButton(onPressed: onRetry, child: Text(strings.tryAgain)),
            ],
          ),
        ),
      ),
    );
  }
}
