import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/universe_theme.dart';
import '../../../../core/l10n/sky_strings.dart';

class UniverseLoadingShell extends ConsumerWidget {
  const UniverseLoadingShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(skyStringsProvider);
    return Center(
      child: Semantics(
        label: strings.loadingSemantics,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(
                color: HeurekaTokens.accent,
                strokeWidth: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              strings.loadingThoughts,
              style: const TextStyle(
                color: HeurekaTokens.inkSoft,
                fontSize: 12,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
