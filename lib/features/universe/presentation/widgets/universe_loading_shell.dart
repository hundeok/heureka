import 'package:flutter/material.dart';

import '../../../../app/theme/universe_theme.dart';

class UniverseLoadingShell extends StatelessWidget {
  const UniverseLoadingShell({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Semantics(
      label: 'Ideas are entering the sky',
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(
              color: HeurekaTokens.accent,
              strokeWidth: 1.4,
            ),
          ),
          SizedBox(height: 14),
          Text(
            'Gathering thoughts',
            style: TextStyle(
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
