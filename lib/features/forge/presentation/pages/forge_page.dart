import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/universe_theme.dart';
import '../../../../core/l10n/sky_content_l10n.dart';
import '../../../../core/l10n/sky_locale.dart';
import '../../../../core/l10n/sky_strings.dart';
import '../../../../core/providers/feedback_provider.dart';
import '../../../constellation/presentation/providers/constellation_provider.dart';
import '../../../universe/domain/entities/discovery.dart';
import '../../../universe/domain/entities/discovery_lineage.dart';
import '../../../universe/presentation/providers/universe_provider.dart';
import '../../domain/entities/forge_spec.dart';
import '../providers/forge_provider.dart';

/// Stage 5–7 Forge (`MAKE IT`) & AI Creation Gateway workspace (Blueprint §16–§18).
/// Accessible exclusively from Constellation so the Sky playground remains pure.
class ForgePage extends ConsumerStatefulWidget {
  const ForgePage({super.key, required this.discoveryId});

  final String discoveryId;

  @override
  ConsumerState<ForgePage> createState() => _ForgePageState();
}

class _ForgePageState extends ConsumerState<ForgePage> {
  ForgeBuildMode _mode = ForgeBuildMode.weekendPrototype;
  bool _copied = false;

  void _copySpec(ForgeSpec spec, SkyStrings strings) {
    unawaited(
      Clipboard.setData(
        ClipboardData(text: spec.toMarkdownHandoff(isKorean: strings.ko)),
      ),
    );
    ref.read(feedbackServiceProvider).saveDiscovery();
    setState(() => _copied = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(strings.forgeCopiedSnackbar),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(skyStringsProvider);
    final lang = ref.watch(skyLanguageProvider);
    final contentL10n =
        ref.watch(skyContentL10nProvider).asData?.value ?? SkyContentL10n.empty;
    final discoveryAsync = ref.watch(
      forgeDiscoveryProvider(widget.discoveryId),
    );
    final lineageAsync = ref.watch(
      discoveryLineageProvider(widget.discoveryId),
    );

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
                      tooltip: strings.backToConstellationTooltip,
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.forgeEyebrow,
                            style: const TextStyle(
                              color: HeurekaTokens.warm,
                              fontSize: 10,
                              letterSpacing: 1.8,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            strings.forgeHeading,
                            style: const TextStyle(
                              fontSize: 21,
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
                child: discoveryAsync.when(
                  loading: () => const Center(
                    child: SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 1.6,
                        color: HeurekaTokens.accent,
                      ),
                    ),
                  ),
                  error: (_, _) =>
                      _ForgeUnavailable(message: strings.forgeLoadError),
                  data: (discovery) {
                    if (discovery == null) {
                      return _ForgeUnavailable(
                        message: strings.forgeMissingDiscovery,
                      );
                    }
                    return _buildForgeBody(
                      discovery,
                      lineageAsync.asData?.value ?? const [],
                      strings,
                      lang,
                      contentL10n,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildForgeBody(
    Discovery rawDiscovery,
    List<DiscoveryLineage> lineageChain,
    SkyStrings strings,
    SkyLanguage lang,
    SkyContentL10n contentL10n,
  ) {
    final repo = ref.read(universeRepositoryProvider);
    final seedLabels = rawDiscovery.atomIds
        .map(
          (id) => contentL10n.atomLabelById(
            id,
            repo.atomById(id)?.label ?? id.replaceAll('_', ' '),
            lang,
          ),
        )
        .toList(growable: false);
    final discovery = contentL10n.localizeDiscovery(
      rawDiscovery,
      lang,
      localizedIngredients: seedLabels,
    );
    final spec = ref
        .read(forgeSpecSynthesizerProvider)
        .synthesize(
          discovery: discovery,
          seedAtomLabels: seedLabels,
          mode: _mode,
          lineageChain: lineageChain,
          isKorean: lang.isKorean,
        );
    final markdownPreview = spec.toMarkdownHandoff(isKorean: lang.isKorean);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 44),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'GEN ${spec.generation}  ·  ${spec.seedAtoms.join(' × ')}',
                style: const TextStyle(
                  color: HeurekaTokens.accentDeep,
                  fontSize: 11.5,
                  letterSpacing: 1.1,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                spec.title,
                key: const Key('forge-title'),
                style: const TextStyle(
                  color: HeurekaTokens.ink,
                  fontSize: 30,
                  height: 1.12,
                  letterSpacing: -0.7,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 18),
              _ForgeSectionLabel(strings.forgeBuildShape),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ForgeBuildMode.values
                    .map((mode) {
                      final selected = mode == _mode;
                      return ChoiceChip(
                        key: Key('forge-mode-${mode.name}'),
                        label: Text(
                          strings.forgeModeLabel(mode),
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: selected ? Colors.white : HeurekaTokens.ink,
                          ),
                        ),
                        selected: selected,
                        selectedColor: HeurekaTokens.ink,
                        checkmarkColor: Colors.white,
                        backgroundColor: Colors.white.withValues(alpha: 0.85),
                        side: BorderSide(
                          color: selected ? HeurekaTokens.ink : Colors.white,
                        ),
                        onSelected: (_) {
                          ref.read(feedbackServiceProvider).tapCloud();
                          setState(() {
                            _mode = mode;
                            _copied = false;
                          });
                        },
                      );
                    })
                    .toList(growable: false),
              ),
              const SizedBox(height: 20),
              _ForgeCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ForgeSectionLabel(strings.forgeOneLine),
                    const SizedBox(height: 8),
                    Text(
                      spec.oneLineDefinition,
                      key: const Key('forge-one-line'),
                      style: const TextStyle(
                        color: HeurekaTokens.ink,
                        fontSize: 16.5,
                        height: 1.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Divider(height: 1, color: HeurekaTokens.line),
                    const SizedBox(height: 14),
                    _ForgeSectionLabel(strings.forgeFirstValidation),
                    const SizedBox(height: 6),
                    Text(
                      spec.firstValidationQuestion,
                      style: const TextStyle(
                        color: HeurekaTokens.inkSoft,
                        fontSize: 14,
                        height: 1.55,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _ForgeCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ForgeSectionLabel(strings.forgeMvpScope),
                    const SizedBox(height: 12),
                    for (var i = 0; i < spec.mvpScope.length; i++) ...[
                      _BulletRow(
                        bullet: '${i + 1}',
                        bulletColor: HeurekaTokens.accentDeep,
                        text: spec.mvpScope[i],
                      ),
                      if (i < spec.mvpScope.length - 1)
                        const SizedBox(height: 10),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _ForgeCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ForgeSectionLabel(strings.forgeNonGoals),
                    const SizedBox(height: 12),
                    for (var i = 0; i < spec.explicitNonGoals.length; i++) ...[
                      _BulletRow(
                        bullet: '×',
                        bulletColor: HeurekaTokens.warm,
                        text: spec.explicitNonGoals[i],
                      ),
                      if (i < spec.explicitNonGoals.length - 1)
                        const SizedBox(height: 10),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _ForgeCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ForgeSectionLabel(strings.forgePlan),
                    const SizedBox(height: 12),
                    for (var i = 0; i < spec.milestones.length; i++) ...[
                      _MilestoneTile(milestone: spec.milestones[i]),
                      if (i < spec.milestones.length - 1)
                        const SizedBox(height: 12),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _ForgeCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ForgeSectionLabel(strings.forgeHandoff),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: HeurekaTokens.surface,
                        border: Border.all(color: HeurekaTokens.line),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: SelectableText(
                        markdownPreview,
                        key: const Key('forge-markdown-preview'),
                        style: const TextStyle(
                          fontFamily: 'Menlo',
                          fontSize: 11.5,
                          height: 1.5,
                          color: HeurekaTokens.inkSoft,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        key: const Key('forge-copy-spec'),
                        onPressed: () => _copySpec(spec, strings),
                        icon: Icon(
                          _copied ? Icons.check_rounded : Icons.copy_rounded,
                          size: 18,
                        ),
                        label: Text(
                          _copied
                              ? strings.forgeCopiedSpec
                              : strings.forgeCopySpec,
                        ),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 54),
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
    );
  }
}

class _ForgeCard extends StatelessWidget {
  const _ForgeCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.84),
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: Colors.white),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Padding(padding: const EdgeInsets.all(20), child: child),
    );
  }
}

class _ForgeSectionLabel extends StatelessWidget {
  const _ForgeSectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: HeurekaTokens.inkFaint,
        fontSize: 10.5,
        letterSpacing: 1.4,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _BulletRow extends StatelessWidget {
  const _BulletRow({
    required this.bullet,
    required this.bulletColor,
    required this.text,
  });

  final String bullet;
  final Color bulletColor;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bulletColor.withValues(alpha: 0.14),
            shape: BoxShape.circle,
          ),
          child: Text(
            bullet,
            style: TextStyle(
              color: bulletColor,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: HeurekaTokens.inkSoft,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}

class _MilestoneTile extends StatelessWidget {
  const _MilestoneTile({required this.milestone});

  final ForgeMilestone milestone;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: HeurekaTokens.surface,
        border: Border.all(color: HeurekaTokens.line),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${milestone.dayLabel.toUpperCase()} · ${milestone.headline}',
            style: const TextStyle(
              color: HeurekaTokens.ink,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            milestone.deliverable,
            style: const TextStyle(
              color: HeurekaTokens.inkSoft,
              fontSize: 13.5,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _ForgeUnavailable extends StatelessWidget {
  const _ForgeUnavailable({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: HeurekaTokens.inkSoft, fontSize: 15),
        ),
      ),
    );
  }
}
