import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/universe_theme.dart';
import '../../../../core/l10n/sky_content_l10n.dart';
import '../../../../core/l10n/sky_locale.dart';
import '../../../../core/l10n/sky_strings.dart';
import '../../../../core/providers/feedback_provider.dart';
import '../../../../core/widgets/sky_dismissible_sheet.dart';
import '../../../constellation/presentation/providers/constellation_provider.dart';
import '../../../universe/data/datasources/remote_collision_synthesizer.dart';
import '../../../universe/domain/entities/discovery.dart';
import '../../../universe/domain/entities/discovery_lineage.dart';
import '../../../universe/presentation/providers/universe_provider.dart';
import 'sky_fusion_weave.dart';
import 'sky_share_card_sheet.dart';

class DiscoverySheet extends ConsumerStatefulWidget {
  const DiscoverySheet({
    super.key,
    required this.discovery,
    required this.onClose,
    this.onSaved,
    this.onSendToSky,
  });

  final Discovery discovery;
  final VoidCallback onClose;
  final VoidCallback? onSaved;
  final ValueChanged<Discovery>? onSendToSky;

  @override
  ConsumerState<DiscoverySheet> createState() => _DiscoverySheetState();
}

class _DiscoverySheetState extends ConsumerState<DiscoverySheet> {
  final ScrollController _scrollController = ScrollController();
  bool _saving = false;
  bool _enhancing = false;
  bool _liveUpgraded = false;
  Future<List<DiscoveryMutation>>? _pendingMutationsFuture;
  late final List<Discovery> _evolutionStack;

  Discovery get _active => _evolutionStack.last;

  @override
  void initState() {
    super.initState();
    _evolutionStack = [widget.discovery];
    if (widget.discovery.originType != DiscoveryOriginType.curated) {
      final config = ref.read(liveUniverseConfigProvider);
      if (config.isRemoteConfigured) {
        final lang = ref.read(skyLanguageProvider);
        final cached = ref
            .read(collisionSynthesizerProvider)
            .peekCached(
              discoveryId: widget.discovery.id,
              languageCode: lang.code,
            );
        if (cached != null) {
          _evolutionStack[0] = _applyUpgradeToBase(widget.discovery, cached);
          _liveUpgraded = true;
        } else {
          // Hold the sheet in the serene orbital weave graphic until live AI
          // responds so users NEVER see a cliché placeholder flash before the
          // real concept appears.
          _enhancing = true;
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => unawaited(_requestLiveSynthesisUpgrade()),
          );
        }
      }
    }
  }

  Discovery _applyUpgradeToBase(Discovery base, LiveFusionUpgrade upgrade) {
    return base.copyWith(
      title: upgrade.title,
      pitch: upgrade.pitch,
      whyItWorks: upgrade.whyItWorks,
      possibleForms: upgrade.possibleForms.isNotEmpty
          ? upgrade.possibleForms
          : base.possibleForms,
      tags: upgrade.tags.isNotEmpty ? upgrade.tags : base.tags,
      mutations: upgrade.mutations.isNotEmpty
          ? upgrade.mutations
          : base.mutations,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _requestLiveSynthesisUpgrade() async {
    if (!mounted) return;
    if (!ref.read(liveUniverseConfigProvider).isRemoteConfigured) {
      if (_enhancing) setState(() => _enhancing = false);
      return;
    }

    final lang = ref.read(skyLanguageProvider);
    final contentL10n =
        ref.read(skyContentL10nProvider).asData?.value ?? SkyContentL10n.empty;
    final repo = ref.read(universeRepositoryProvider);
    final labels = widget.discovery.atomIds
        .map(
          (id) => contentL10n.atomLabelById(
            id,
            repo.atomById(id)?.label ?? id.replaceAll('_', ' '),
            lang,
          ),
        )
        .toList(growable: false);

    final upgrade = await ref
        .read(collisionSynthesizerProvider)
        .enhance(
          discovery: widget.discovery,
          ingredientLabels: labels,
          languageCode: lang.code,
        );
    if (!mounted) return;
    if (upgrade == null || _evolutionStack.length != 1) {
      setState(() => _enhancing = false);
      return;
    }

    final base = _evolutionStack.first;
    final upgraded = _applyUpgradeToBase(base, upgrade);
    setState(() {
      _evolutionStack[0] = upgraded;
      _enhancing = false;
      _liveUpgraded = true;
    });

    // Phase 2: Silently warm bespoke AI mutations while the user reads the
    // main card (zero layout shift on screen!).
    if (upgrade.mutations.isEmpty) {
      final fut = ref
          .read(collisionSynthesizerProvider)
          .enhanceMutations(
            discovery: upgraded,
            ingredientLabels: labels,
            languageCode: lang.code,
          );
      _pendingMutationsFuture = fut;
      unawaited(
        fut.then((mutations) {
          if (!mounted || mutations.isEmpty) return;
          if (_evolutionStack.isEmpty) return;
          setState(() {
            _evolutionStack[0] = _evolutionStack[0].copyWith(
              mutations: mutations,
            );
          });
        }),
      );
    }
  }

  Future<void> _applyMutation(DiscoveryMutation mutation) async {
    var chosen = mutation;
    final pending = _pendingMutationsFuture;
    if (pending != null && _evolutionStack.length == 1) {
      final aiMutations = await pending;
      if (!mounted) return;
      for (final m in aiMutations) {
        if (m.axis == mutation.axis) {
          chosen = m;
          break;
        }
      }
    }
    final derived = _active.deriveMutation(chosen);
    ref.read(feedbackServiceProvider).mutateIdea();
    _recordTaste(_active);
    setState(() {
      _evolutionStack.add(derived);
    });
  }

  void _stepBackGeneration() {
    if (_evolutionStack.length <= 1) return;
    ref.read(feedbackServiceProvider).grabCloud();
    setState(() {
      _evolutionStack.removeLast();
    });
  }

  void _recordTaste(Discovery discovery) {
    final repo = ref.read(universeRepositoryProvider);
    final atoms = discovery.atomIds.map(repo.atomById).nonNulls.toList();
    if (atoms.isNotEmpty) {
      ref.read(tasteTrackerProvider).recordSaveOrMutate(atoms);
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final constellation = ref.read(constellationRepositoryProvider);
    for (final step in _evolutionStack) {
      await constellation.saveDiscovery(step);
    }
    _recordTaste(_active);
    ref.invalidate(savedDiscoveriesProvider);
    if (!mounted) return;
    widget.onSaved?.call();
    ref.read(feedbackServiceProvider).saveDiscovery();
    Navigator.of(context).pop();
  }

  void _sendToSky() {
    final callback = widget.onSendToSky;
    if (callback == null) return;
    _recordTaste(_active);
    ref.read(feedbackServiceProvider).keepOrbit();
    callback(_active);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(skyStringsProvider);
    final lang = ref.watch(skyLanguageProvider);
    final contentL10n =
        ref.watch(skyContentL10nProvider).asData?.value ?? SkyContentL10n.empty;
    final repo = ref.read(universeRepositoryProvider);
    final ingredientLabels = _active.atomIds
        .map(
          (id) => contentL10n.atomLabelById(
            id,
            repo.atomById(id)?.label ?? id.replaceAll('_', ' '),
            lang,
          ),
        )
        .toList(growable: false);
    final discovery = contentL10n.localizeDiscovery(
      _active,
      lang,
      localizedIngredients: ingredientLabels,
    );
    final screen = MediaQuery.sizeOf(context);
    final wide = screen.width >= 700;
    final canStepBack = _evolutionStack.length > 1;

    return Align(
      alignment: Alignment.bottomCenter,
      heightFactor: 1.0,
      widthFactor: 1.0,
      child: SkyDismissibleSheet(
        scrollController: _scrollController,
        onDismiss: widget.onClose,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: wide ? 680 : double.infinity,
            maxHeight: screen.height * (wide ? 0.84 : 0.86),
          ),
          child: Material(
            color: HeurekaTokens.paper,
            clipBehavior: Clip.antiAlias,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(HeurekaTokens.radiusLarge),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      wide ? 48 : 24,
                      12,
                      wide ? 40 : 16,
                      4,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Center(
                          child: Container(
                            width: 42,
                            height: 4,
                            decoration: BoxDecoration(
                              color: HeurekaTokens.line,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(
                              Icons.flare_rounded,
                              size: 18,
                              color: HeurekaTokens.warm,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      strings.originEyebrow(discovery),
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: HeurekaTokens.inkFaint,
                                        fontSize: 11,
                                        letterSpacing: 1.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  if ((_liveUpgraded || _enhancing) &&
                                      !canStepBack) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      key: Key(
                                        _liveUpgraded
                                            ? 'live-synthesis-badge'
                                            : 'live-synthesis-pending',
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color:
                                            (_liveUpgraded
                                                    ? HeurekaTokens.warm
                                                    : HeurekaTokens.accent)
                                                .withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        _liveUpgraded
                                            ? strings.liveSynthesisBadge
                                            : strings.liveSynthesisPending,
                                        style: TextStyle(
                                          color: _liveUpgraded
                                              ? HeurekaTokens.ink
                                              : HeurekaTokens.accentDeep,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            if (canStepBack)
                              TextButton.icon(
                                key: const Key('mutation-back'),
                                onPressed: _stepBackGeneration,
                                icon: const Icon(Icons.undo_rounded, size: 15),
                                label: Text(
                                  'Gen ${_evolutionStack.length - 1}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                style: TextButton.styleFrom(
                                  foregroundColor: HeurekaTokens.accentDeep,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                ),
                              ),
                            IconButton(
                              key: const Key('share-discovery-card'),
                              tooltip: strings.sharePosterTooltip,
                              onPressed: () => showSkyShareCardSheet(
                                context: context,
                                discovery: discovery,
                                ingredientLabels: ingredientLabels,
                              ),
                              icon: const Icon(
                                Icons.ios_share_rounded,
                                size: 20,
                                color: HeurekaTokens.inkSoft,
                              ),
                            ),
                            IconButton(
                              tooltip: strings.closeTooltip,
                              onPressed: widget.onClose,
                              icon: const Icon(Icons.close_rounded),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      physics: const ClampingScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        wide ? 48 : 24,
                        2,
                        wide ? 48 : 24,
                        32,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (ingredientLabels.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              ingredientLabels.join('  ×  '),
                              style: const TextStyle(
                                color: HeurekaTokens.accent,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          const SizedBox(height: 14),
                          AnimatedSwitcher(
                            duration: HeurekaTokens.motionShort,
                            child: _enhancing
                                ? SkyFusionWeave(
                                    key: const ValueKey<String>(
                                      'fusion-weave-active',
                                    ),
                                    statusText: strings.liveFusionWeaving,
                                  )
                                : Column(
                                    key: ValueKey<String>(
                                      '${discovery.id}|${discovery.title}',
                                    ),
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        discovery.title,
                                        key: const Key('discovery-title'),
                                        style: TextStyle(
                                          color: HeurekaTokens.ink,
                                          fontSize: wide
                                              ? 36
                                              : (strings.ko ? 25 : 29),
                                          height: strings.ko ? 1.24 : 1.12,
                                          letterSpacing: strings.ko
                                              ? -0.5
                                              : -0.7,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        discovery.pitch,
                                        key: const Key('discovery-pitch'),
                                        style: const TextStyle(
                                          color: HeurekaTokens.inkSoft,
                                          fontSize: 18,
                                          height: 1.52,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                      const SizedBox(height: 22),
                                      Wrap(
                                        spacing: 18,
                                        runSpacing: 8,
                                        children: [
                                          _Score(
                                            label: strings.noveltyLabel,
                                            value: strings.scoreLabel(
                                              discovery.noveltyScore,
                                            ),
                                          ),
                                          _Score(
                                            label: strings.feasibilityLabel,
                                            value: strings.scoreLabel(
                                              discovery.feasibilityScore,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 26),
                                      _SectionLabel(strings.whyItHoldsTogether),
                                      const SizedBox(height: 10),
                                      Text(
                                        discovery.whyItWorks,
                                        key: const Key('discovery-why'),
                                        style: const TextStyle(
                                          color: HeurekaTokens.inkSoft,
                                          fontSize: 15.5,
                                          height: 1.62,
                                        ),
                                      ),
                                      if (discovery.mutations.isNotEmpty) ...[
                                        const SizedBox(height: 26),
                                        _SectionLabel(strings.mutateThisSpark),
                                        const SizedBox(height: 10),
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 8,
                                          children: [
                                            for (
                                              var idx = 0;
                                              idx < discovery.mutations.length;
                                              idx++
                                            )
                                              ActionChip(
                                                key: Key(
                                                  'mutate-chip-${discovery.mutations[idx].axis.name}',
                                                ),
                                                avatar: const Icon(
                                                  Icons.auto_awesome_rounded,
                                                  size: 15,
                                                  color: HeurekaTokens.warm,
                                                ),
                                                label: Text(
                                                  discovery
                                                      .mutations[idx]
                                                      .label,
                                                  style: const TextStyle(
                                                    color: HeurekaTokens.ink,
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                                backgroundColor:
                                                    HeurekaTokens.surface,
                                                side: const BorderSide(
                                                  color: HeurekaTokens.line,
                                                ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(99),
                                                ),
                                                onPressed: () => _applyMutation(
                                                  _active.mutations[idx],
                                                ),
                                              ),
                                          ],
                                        ),
                                      ],
                                      if (discovery
                                          .possibleForms
                                          .isNotEmpty) ...[
                                        const SizedBox(height: 24),
                                        _SectionLabel(strings.possibleForms),
                                        const SizedBox(height: 10),
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 8,
                                          children: discovery.possibleForms
                                              .map((form) => _Pill(label: form))
                                              .toList(growable: false),
                                        ),
                                      ],
                                      const SizedBox(height: 18),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: discovery.tags
                                            .map(
                                              (tag) => _Pill(
                                                label: '#$tag',
                                                quiet: true,
                                              ),
                                            )
                                            .toList(growable: false),
                                      ),
                                    ],
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (!_enhancing)
                    Container(
                      padding: EdgeInsets.fromLTRB(
                        wide ? 48 : 24,
                        12,
                        wide ? 48 : 24,
                        16,
                      ),
                      decoration: const BoxDecoration(
                        color: HeurekaTokens.paper,
                        border: Border(
                          top: BorderSide(color: HeurekaTokens.line),
                        ),
                      ),
                      child: Row(
                        children: [
                          if (widget.onSendToSky != null) ...[
                            Expanded(
                              flex: 4,
                              child: OutlinedButton.icon(
                                key: const Key('send-to-sky'),
                                onPressed: _saving ? null : _sendToSky,
                                icon: const Icon(
                                  Icons.cloud_upload_outlined,
                                  size: 17,
                                ),
                                label: Text(
                                  strings.sendToSky,
                                  maxLines: 1,
                                  softWrap: false,
                                ),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 52),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  foregroundColor: HeurekaTokens.ink,
                                  side: const BorderSide(
                                    color: HeurekaTokens.line,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                          ],
                          Expanded(
                            flex: 5,
                            child: FilledButton.icon(
                              key: const Key('save-discovery'),
                              onPressed: _saving ? null : _save,
                              icon: _saving
                                  ? const SizedBox.square(
                                      dimension: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.add_rounded, size: 18),
                              label: Text(
                                strings.saveAction,
                                maxLines: 1,
                                softWrap: false,
                              ),
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 52),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                                backgroundColor: HeurekaTokens.ink,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => Text(
    label,
    style: const TextStyle(
      color: HeurekaTokens.inkFaint,
      fontSize: 11,
      letterSpacing: 1.3,
      fontWeight: FontWeight.w700,
    ),
  );
}

class _Score extends StatelessWidget {
  const _Score({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 7,
        height: 7,
        decoration: const BoxDecoration(
          color: HeurekaTokens.warm,
          shape: BoxShape.circle,
        ),
      ),
      const SizedBox(width: 7),
      Text('$label · $value', style: const TextStyle(fontSize: 13)),
    ],
  );
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, this.quiet = false});
  final String label;
  final bool quiet;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: quiet ? Colors.transparent : HeurekaTokens.surface,
      border: Border.all(color: HeurekaTokens.line),
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      label,
      style: TextStyle(
        color: quiet ? HeurekaTokens.inkFaint : HeurekaTokens.inkSoft,
        fontSize: 12,
      ),
    ),
  );
}
