import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/universe_theme.dart';
import '../widgets/universe_canvas.dart';

class UniversePage extends StatelessWidget {
  const UniversePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          const UniverseCanvas(),
          SafeArea(
            child: IgnorePointer(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'HEUREKA',
                      style: TextStyle(
                        color: HeurekaTokens.ink,
                        fontSize: 13,
                        letterSpacing: 2.8,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Touch a thought. See what gathers.',
                      style: TextStyle(
                        color: HeurekaTokens.inkSoft,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: Semantics(
        label: 'Open your Constellation',
        button: true,
        child: FloatingActionButton.small(
          heroTag: 'constellation',
          tooltip: 'Your constellation',
          backgroundColor: HeurekaTokens.paper.withValues(alpha: 0.9),
          foregroundColor: HeurekaTokens.ink,
          elevation: 1,
          onPressed: () => context.push('/constellation'),
          child: const Icon(Icons.blur_on_rounded),
        ),
      ),
    );
  }
}
