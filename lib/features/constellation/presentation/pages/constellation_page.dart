import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/universe_theme.dart';
import '../../../universe/domain/entities/discovery.dart';
import '../providers/constellation_provider.dart';

class ConstellationPage extends ConsumerWidget {
  const ConstellationPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFDCECF1), HeurekaTokens.paper],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 20, 4),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Back to the sky',
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CONSTELLATION',
                            style: TextStyle(
                              color: HeurekaTokens.inkFaint,
                              fontSize: 10,
                              letterSpacing: 1.8,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Ideas worth returning to',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ref
                    .watch(savedDiscoveriesProvider)
                    .when(
                      loading: () => const _ConstellationLoading(),
                      error: (error, stack) => _ConstellationError(
                        onRetry: () => ref.invalidate(savedDiscoveriesProvider),
                      ),
                      data: (items) => items.isEmpty
                          ? const _EmptyConstellation()
                          : _DiscoveryCollection(items: items),
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DiscoveryCollection extends StatelessWidget {
  const _DiscoveryCollection({required this.items});
  final List<Discovery> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1000
            ? 3
            : constraints.maxWidth >= 650
            ? 2
            : 1;
        final width = columns == 1
            ? constraints.maxWidth
            : (constraints.maxWidth - 24 * (columns - 1)) / columns;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            constraints.maxWidth >= 700 ? 40 : 20,
            28,
            constraints.maxWidth >= 700 ? 40 : 20,
            48,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Wrap(
                spacing: 24,
                runSpacing: 24,
                children: [
                  for (var index = 0; index < items.length; index++)
                    SizedBox(
                      width: width.clamp(280, 380),
                      child: _DiscoveryTile(
                        discovery: items[index],
                        index: index,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DiscoveryTile extends StatelessWidget {
  const _DiscoveryTile({required this.discovery, required this.index});
  final Discovery discovery;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Saved discovery: ${discovery.title}',
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.78),
          border: Border.all(color: Colors.white),
          borderRadius: BorderRadius.circular(HeurekaTokens.radiusMedium),
          boxShadow: const [
            BoxShadow(
              color: Color(0x12456E82),
              blurRadius: 30,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  index.isEven ? Icons.blur_on_rounded : Icons.flare_rounded,
                  size: 17,
                  color: index.isEven
                      ? HeurekaTokens.accent
                      : HeurekaTokens.warm,
                ),
                const Spacer(),
                Text(
                  '${discovery.atomIds.length} thoughts',
                  style: const TextStyle(
                    color: HeurekaTokens.inkFaint,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            Text(
              discovery.title,
              style: const TextStyle(
                color: HeurekaTokens.ink,
                fontSize: 22,
                height: 1.15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              discovery.pitch,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: HeurekaTokens.inkSoft,
                fontSize: 14,
                height: 1.55,
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: discovery.tags
                  .take(3)
                  .map(
                    (tag) => Text(
                      '#$tag',
                      style: const TextStyle(
                        color: HeurekaTokens.inkFaint,
                        fontSize: 11,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyConstellation extends StatelessWidget {
  const _EmptyConstellation();
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.blur_on_rounded, size: 52, color: HeurekaTokens.accent),
            SizedBox(height: 22),
            Text(
              'Your sky is still open.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 10),
            Text(
              'Explore the sky and collide thoughts to begin your constellation.',
              textAlign: TextAlign.center,
              style: TextStyle(color: HeurekaTokens.inkSoft, height: 1.5),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ConstellationLoading extends StatelessWidget {
  const _ConstellationLoading();
  @override
  Widget build(BuildContext context) => const Center(
    child: SizedBox.square(
      dimension: 24,
      child: CircularProgressIndicator(
        strokeWidth: 1.5,
        color: HeurekaTokens.accent,
      ),
    ),
  );
}

class _ConstellationError extends StatelessWidget {
  const _ConstellationError({required this.onRetry});
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('Your constellation is hidden for a moment.'),
        const SizedBox(height: 12),
        TextButton(onPressed: onRetry, child: const Text('Try again')),
      ],
    ),
  );
}
