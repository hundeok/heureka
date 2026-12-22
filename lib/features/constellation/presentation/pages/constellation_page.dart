import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/universe_theme.dart';
import '../../../../core/l10n/sky_content_l10n.dart';
import '../../../../core/l10n/sky_locale.dart';
import '../../../../core/l10n/sky_strings.dart';
import '../../../../core/providers/feedback_provider.dart';
import '../../../universe/domain/entities/discovery.dart';
import '../../../universe/domain/entities/discovery_lineage.dart';
import '../../../universe/domain/entities/idea_atom.dart';
import '../../../universe/presentation/providers/universe_provider.dart';
import '../providers/constellation_provider.dart';
import '../widgets/constellation_detail_sheet.dart';
import '../widgets/constellation_map_view.dart';

enum _ConstellationTab { discoveries, starMap, keptClouds }

class ConstellationPage extends ConsumerStatefulWidget {
  const ConstellationPage({super.key});

  @override
  ConsumerState<ConstellationPage> createState() => _ConstellationPageState();
}

class _ConstellationPageState extends ConsumerState<ConstellationPage> {
  _ConstellationTab _tab = _ConstellationTab.discoveries;

  Future<void> _openDetail(Discovery discovery) async {
    final strings = ref.read(skyStringsProvider);
    final lang = ref.read(skyLanguageProvider);
    final contentL10n =
        ref.read(skyContentL10nProvider).asData?.value ?? SkyContentL10n.empty;
    final localizedTitle = contentL10n.localizeDiscovery(discovery, lang).title;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (context) => ConstellationDetailSheet(
        discovery: discovery,
        onDeleted: () {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(strings.removedDiscoveryBanner(localizedTitle)),
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
        onSendToSky: (selected) {
          ref
              .read(universeSessionProvider.notifier)
              .sendDiscoveryToSky(selected);
          ref.read(feedbackServiceProvider).keepOrbit();
          if (mounted) context.pop();
        },
        onOpenForge: (selected) {
          ref.read(feedbackServiceProvider).tapCloud();
          if (mounted) {
            unawaited(
              context.push(
                '${AppRoutes.forge}/${Uri.encodeComponent(selected.id)}',
              ),
            );
          }
        },
      ),
    );
  }

  Future<void> _removeKeptAtom(IdeaAtom atom) async {
    await ref.read(constellationRepositoryProvider).deleteAtom(atom.id);
    ref.invalidate(savedAtomsProvider);
    final kept = await ref
        .read(constellationRepositoryProvider)
        .getSavedAtoms();
    ref
        .read(universeSessionProvider.notifier)
        .setKeptAtoms(kept.map((a) => a.id).toSet());
    ref.read(feedbackServiceProvider).grabCloud();
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(skyStringsProvider);
    final lang = ref.watch(skyLanguageProvider);
    final contentL10n =
        ref.watch(skyContentL10nProvider).asData?.value ?? SkyContentL10n.empty;
    final discoveriesAsync = ref.watch(savedDiscoveriesProvider);
    final atomsAsync = ref.watch(savedAtomsProvider);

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
                      tooltip: strings.backToSkyTooltip,
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.constellationEyebrow,
                            style: const TextStyle(
                              color: HeurekaTokens.inkFaint,
                              fontSize: 10,
                              letterSpacing: 1.8,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            strings.constellationHeading,
                            style: const TextStyle(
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
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
                child: Row(
                  children: [
                    _TabChip(
                      key: const Key('tab-discoveries'),
                      label: strings.tabDiscoveries,
                      selected: _tab == _ConstellationTab.discoveries,
                      onTap: () =>
                          setState(() => _tab = _ConstellationTab.discoveries),
                    ),
                    const SizedBox(width: 8),
                    _TabChip(
                      key: const Key('tab-star-map'),
                      label: strings.tabStarMap,
                      selected: _tab == _ConstellationTab.starMap,
                      onTap: () =>
                          setState(() => _tab = _ConstellationTab.starMap),
                    ),
                    const SizedBox(width: 8),
                    _TabChip(
                      key: const Key('tab-kept-clouds'),
                      label: strings.tabKeptClouds,
                      selected: _tab == _ConstellationTab.keptClouds,
                      onTap: () =>
                          setState(() => _tab = _ConstellationTab.keptClouds),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: switch (_tab) {
                  _ConstellationTab.discoveries => discoveriesAsync.when(
                    loading: () => const _ConstellationLoading(),
                    error: (error, stack) => _ConstellationError(
                      strings: strings,
                      onRetry: () => ref.invalidate(savedDiscoveriesProvider),
                    ),
                    data: (items) => items.isEmpty
                        ? _EmptyConstellation(strings: strings)
                        : _DiscoveryCollection(
                            items: items,
                            strings: strings,
                            lang: lang,
                            contentL10n: contentL10n,
                            onSelect: _openDetail,
                          ),
                  ),
                  _ConstellationTab.starMap => discoveriesAsync.when(
                    loading: () => const _ConstellationLoading(),
                    error: (error, stack) => _ConstellationError(
                      strings: strings,
                      onRetry: () => ref.invalidate(savedDiscoveriesProvider),
                    ),
                    data: (items) => items.isEmpty
                        ? _EmptyConstellation(strings: strings)
                        : ConstellationMapView(
                            discoveries: items
                                .map(
                                  (d) => contentL10n.localizeDiscovery(d, lang),
                                )
                                .toList(growable: false),
                            strings: strings,
                            onSelect: (localized) {
                              final raw = items.firstWhere(
                                (d) => d.id == localized.id,
                                orElse: () => localized,
                              );
                              unawaited(_openDetail(raw));
                            },
                          ),
                  ),
                  _ConstellationTab.keptClouds => atomsAsync.when(
                    loading: () => const _ConstellationLoading(),
                    error: (error, stack) => _ConstellationError(
                      strings: strings,
                      onRetry: () => ref.invalidate(savedAtomsProvider),
                    ),
                    data: (atoms) => atoms.isEmpty
                        ? _EmptyKeptClouds(strings: strings)
                        : _KeptAtomsList(
                            atoms: atoms,
                            strings: strings,
                            lang: lang,
                            contentL10n: contentL10n,
                            onRemove: _removeKeptAtom,
                          ),
                  ),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabChip extends StatelessWidget {
  const _TabChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? HeurekaTokens.ink
          : Colors.white.withValues(alpha: 0.72),
      shape: const StadiumBorder(side: BorderSide(color: Colors.white)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : HeurekaTokens.inkSoft,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _DiscoveryCollection extends StatelessWidget {
  const _DiscoveryCollection({
    required this.items,
    required this.strings,
    required this.lang,
    required this.contentL10n,
    required this.onSelect,
  });

  final List<Discovery> items;
  final SkyStrings strings;
  final SkyLanguage lang;
  final SkyContentL10n contentL10n;
  final ValueChanged<Discovery> onSelect;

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
            24,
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
                        discovery: contentL10n.localizeDiscovery(
                          items[index],
                          lang,
                        ),
                        strings: strings,
                        index: index,
                        onTap: () => onSelect(items[index]),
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
  const _DiscoveryTile({
    required this.discovery,
    required this.strings,
    required this.index,
    required this.onTap,
  });

  final Discovery discovery;
  final SkyStrings strings;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final gen = discovery.lineage?.generation ?? 1;
    final badgeText = discovery.originType == DiscoveryOriginType.mutated
        ? 'Gen $gen'
        : strings.thoughtsCountBadge(discovery.atomIds.length);

    return Semantics(
      container: true,
      button: true,
      label: 'Saved discovery: ${discovery.title}',
      child: Material(
        color: Colors.white.withValues(alpha: 0.78),
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: Colors.white),
          borderRadius: BorderRadius.circular(HeurekaTokens.radiusMedium),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(HeurekaTokens.radiusMedium),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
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
                      discovery.originType == DiscoveryOriginType.mutated
                          ? Icons.auto_awesome_rounded
                          : index.isEven
                          ? Icons.blur_on_rounded
                          : Icons.flare_rounded,
                      size: 17,
                      color: discovery.originType == DiscoveryOriginType.mutated
                          ? HeurekaTokens.warm
                          : index.isEven
                          ? HeurekaTokens.accent
                          : HeurekaTokens.warm,
                    ),
                    const Spacer(),
                    Text(
                      badgeText,
                      style: const TextStyle(
                        color: HeurekaTokens.inkFaint,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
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
                      .toList(growable: false),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _KeptAtomsList extends StatelessWidget {
  const _KeptAtomsList({
    required this.atoms,
    required this.strings,
    required this.lang,
    required this.contentL10n,
    required this.onRemove,
  });

  final List<IdeaAtom> atoms;
  final SkyStrings strings;
  final SkyLanguage lang;
  final SkyContentL10n contentL10n;
  final ValueChanged<IdeaAtom> onRemove;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
      itemCount: atoms.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final atom = atoms[index];
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.78),
            border: Border.all(color: Colors.white),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.cloud_done_outlined,
                size: 20,
                color: HeurekaTokens.accent,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      contentL10n.atomLabel(atom, lang),
                      style: const TextStyle(
                        color: HeurekaTokens.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      contentL10n.atomSummary(atom, lang),
                      style: const TextStyle(
                        color: HeurekaTokens.inkSoft,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: strings.releaseOrbitTooltip,
                onPressed: () => onRemove(atom),
                icon: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: HeurekaTokens.inkFaint,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _EmptyConstellation extends StatelessWidget {
  const _EmptyConstellation({required this.strings});
  final SkyStrings strings;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.blur_on_rounded,
              size: 52,
              color: HeurekaTokens.accent,
            ),
            const SizedBox(height: 22),
            Text(
              strings.emptyConstellationTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            Text(
              strings.emptyConstellationBody,
              textAlign: TextAlign.center,
              style: const TextStyle(color: HeurekaTokens.inkSoft, height: 1.5),
            ),
          ],
        ),
      ),
    ),
  );
}

class _EmptyKeptClouds extends StatelessWidget {
  const _EmptyKeptClouds({required this.strings});
  final SkyStrings strings;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_queue_rounded,
              size: 48,
              color: HeurekaTokens.accent,
            ),
            const SizedBox(height: 20),
            Text(
              strings.emptyKeptTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            Text(
              strings.emptyKeptBody,
              textAlign: TextAlign.center,
              style: const TextStyle(color: HeurekaTokens.inkSoft, height: 1.5),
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
  const _ConstellationError({required this.strings, required this.onRetry});
  final SkyStrings strings;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(strings.constellationHiddenError),
        const SizedBox(height: 12),
        TextButton(onPressed: onRetry, child: Text(strings.tryAgain)),
      ],
    ),
  );
}
