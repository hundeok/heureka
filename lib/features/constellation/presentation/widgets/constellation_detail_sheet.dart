import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/universe_theme.dart';
import '../../../../core/l10n/sky_content_l10n.dart';
import '../../../../core/l10n/sky_locale.dart';
import '../../../../core/l10n/sky_strings.dart';
import '../../../../core/providers/feedback_provider.dart';
import '../../../../core/widgets/sky_dismissible_sheet.dart';
import '../../../discovery/presentation/widgets/sky_share_card_sheet.dart';
import '../../../universe/domain/entities/discovery.dart';
import '../../../universe/domain/entities/discovery_lineage.dart';
import '../../../universe/presentation/providers/universe_provider.dart';
import '../providers/constellation_provider.dart';

class ConstellationDetailSheet extends ConsumerStatefulWidget {
  const ConstellationDetailSheet({
    super.key,
    required this.discovery,
    required this.onDeleted,
    required this.onSendToSky,
    this.onOpenForge,
  });

  final Discovery discovery;
  final VoidCallback onDeleted;
  final ValueChanged<Discovery> onSendToSky;
  final ValueChanged<Discovery>? onOpenForge;

  @override
  ConsumerState<ConstellationDetailSheet> createState() =>
      _ConstellationDetailSheetState();
}

class _ConstellationDetailSheetState
    extends ConsumerState<ConstellationDetailSheet> {
  final ScrollController _scrollController = ScrollController();
  late Discovery _current;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _current = widget.discovery;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    if (_busy) return;
    setState(() => _busy = true);
    await ref
        .read(constellationRepositoryProvider)
        .deleteDiscovery(_current.id);
    ref.invalidate(savedDiscoveriesProvider);
    if (!mounted) return;
    ref.read(feedbackServiceProvider).grabCloud();
    Navigator.of(context).pop();
    widget.onDeleted();
  }

  Future<void> _mutateAndSave(DiscoveryMutation mutation) async {
    if (_busy) return;
    setState(() => _busy = true);
    final child = _current.deriveMutation(mutation);
    await ref.read(constellationRepositoryProvider).saveDiscovery(child);
    ref.invalidate(savedDiscoveriesProvider);
    ref.invalidate(discoveryFamilyProvider(_current.id));
    ref.invalidate(discoveryFamilyProvider(child.id));
    if (!mounted) return;
    ref.read(feedbackServiceProvider).mutateIdea();
    setState(() {
      _current = child;
      _busy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(skyStringsProvider);
    final lang = ref.watch(skyLanguageProvider);
    final contentL10n =
        ref.watch(skyContentL10nProvider).asData?.value ?? SkyContentL10n.empty;
    final repo = ref.read(universeRepositoryProvider);
    final raw = _current;
    final ingredientLabels = raw.atomIds
        .map(
          (id) => contentL10n.atomLabelById(
            id,
            repo.atomById(id)?.label ?? id.replaceAll('_', ' '),
            lang,
          ),
        )
        .toList(growable: false);
    final discovery = contentL10n.localizeDiscovery(
      raw,
      lang,
      localizedIngredients: ingredientLabels,
    );
    final screen = MediaQuery.sizeOf(context);
    final wide = screen.width >= 700;
    final lineageAsync = ref.watch(discoveryLineageProvider(raw.id));
    final familyAsync = ref.watch(discoveryFamilyProvider(raw.id));

    return Align(
      alignment: Alignment.bottomCenter,
      heightFactor: 1.0,
      widthFactor: 1.0,
      child: SkyDismissibleSheet(
        scrollController: _scrollController,
        onDismiss: () => Navigator.of(context).pop(),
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
                              Icons.auto_awesome_rounded,
                              size: 16,
                              color: HeurekaTokens.accent,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${strings.detailOriginLabel(discovery.originType).toUpperCase()} · GEN ${discovery.lineage?.generation ?? 1}',
                                style: const TextStyle(
                                  color: HeurekaTokens.inkFaint,
                                  fontSize: 11,
                                  letterSpacing: 1.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            IconButton(
                              key: const Key('share-discovery-card'),
                              tooltip: strings.sharePosterTooltip,
                              onPressed: _busy
                                  ? null
                                  : () => showSkyShareCardSheet(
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
                              key: const Key('delete-discovery'),
                              tooltip: strings.removeFromConstellationTooltip,
                              onPressed: _busy ? null : _delete,
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                color: HeurekaTokens.inkSoft,
                              ),
                            ),
                            IconButton(
                              tooltip: strings.closeTooltip,
                              onPressed: () => Navigator.of(context).pop(),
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
                          Text(
                            discovery.title,
                            key: const Key('detail-title'),
                            style: TextStyle(
                              color: HeurekaTokens.ink,
                              fontSize: wide ? 34 : 28,
                              height: 1.1,
                              letterSpacing: -0.7,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            discovery.pitch,
                            style: const TextStyle(
                              color: HeurekaTokens.inkSoft,
                              fontSize: 17.5,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 24),
                          _DetailSectionLabel(strings.whyItHoldsTogether),
                          const SizedBox(height: 8),
                          Text(
                            discovery.whyItWorks,
                            style: const TextStyle(
                              color: HeurekaTokens.inkSoft,
                              fontSize: 15,
                              height: 1.6,
                            ),
                          ),
                          const SizedBox(height: 24),
                          _DetailSectionLabel(strings.ideaDnaHeading),
                          const SizedBox(height: 10),
                          lineageAsync.when(
                            loading: () => Text(
                              strings.tracingLineage,
                              style: const TextStyle(
                                color: HeurekaTokens.inkFaint,
                                fontSize: 13,
                              ),
                            ),
                            error: (_, _) => const SizedBox.shrink(),
                            data: (chain) => _LineageTimeline(
                              discovery: discovery,
                              chain: chain,
                              ingredientLabels: ingredientLabels,
                              family: familyAsync.asData?.value ?? const [],
                              strings: strings,
                              lang: lang,
                              contentL10n: contentL10n,
                              onSelectNode: (selected) {
                                if (selected.id == _current.id) return;
                                ref.read(feedbackServiceProvider).tapCloud();
                                setState(() => _current = selected);
                              },
                            ),
                          ),
                          if (discovery.mutations.isNotEmpty) ...[
                            const SizedBox(height: 24),
                            _DetailSectionLabel(strings.evolveFurtherHeading),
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
                                      'detail-mutate-${discovery.mutations[idx].axis.name}',
                                    ),
                                    avatar: const Icon(
                                      Icons.auto_awesome_rounded,
                                      size: 15,
                                      color: HeurekaTokens.warm,
                                    ),
                                    label: Text(
                                      discovery.mutations[idx].label,
                                      style: const TextStyle(
                                        color: HeurekaTokens.ink,
                                        fontSize: 13,
                                      ),
                                    ),
                                    backgroundColor: HeurekaTokens.surface,
                                    side: const BorderSide(
                                      color: HeurekaTokens.line,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                    onPressed: _busy
                                        ? null
                                        : () => _mutateAndSave(
                                            raw.mutations[idx],
                                          ),
                                  ),
                              ],
                            ),
                          ],
                          if (discovery.possibleForms.isNotEmpty) ...[
                            const SizedBox(height: 24),
                            _DetailSectionLabel(strings.possibleForms),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: discovery.possibleForms
                                  .map((form) => _DetailPill(label: form))
                                  .toList(growable: false),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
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
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.onOpenForge != null) ...[
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              key: const Key('detail-open-forge'),
                              onPressed: _busy
                                  ? null
                                  : () {
                                      final target = raw;
                                      Navigator.of(context).pop();
                                      widget.onOpenForge!(target);
                                    },
                              icon: const Icon(
                                Icons.construction_rounded,
                                size: 18,
                              ),
                              label: Text(strings.makeItOpenForge),
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 50),
                                backgroundColor: HeurekaTokens.ink,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            key: const Key('detail-send-to-sky'),
                            onPressed: _busy
                                ? null
                                : () {
                                    Navigator.of(context).pop();
                                    widget.onSendToSky(raw);
                                  },
                            icon: const Icon(
                              Icons.cloud_upload_outlined,
                              size: 18,
                            ),
                            label: Text(strings.returnToSkyForCollisions),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 46),
                              foregroundColor: HeurekaTokens.ink,
                              side: const BorderSide(color: HeurekaTokens.line),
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

class _LineageTimeline extends StatelessWidget {
  const _LineageTimeline({
    required this.discovery,
    required this.chain,
    required this.ingredientLabels,
    required this.family,
    required this.strings,
    required this.lang,
    required this.contentL10n,
    required this.onSelectNode,
  });

  final Discovery discovery;
  final List<DiscoveryLineage> chain;
  final List<String> ingredientLabels;
  final List<Discovery> family;
  final SkyStrings strings;
  final SkyLanguage lang;
  final SkyContentL10n contentL10n;
  final ValueChanged<Discovery> onSelectNode;

  @override
  Widget build(BuildContext context) {
    final steps = <String>[
      if (ingredientLabels.isNotEmpty)
        '${strings.lineageRootsPrefix}: ${ingredientLabels.join(' + ')}',
      for (final node in chain)
        node.mutationAxis != null
            ? 'Gen ${node.generation} · ${strings.ko ? '변이' : 'Mutated'} (${node.mutationAxis!.name})'
            : 'Gen ${node.generation} · ${strings.detailOriginLabel(node.originType)}',
      if (chain.isEmpty)
        'Gen ${discovery.lineage?.generation ?? 1} · ${strings.detailOriginLabel(discovery.originType)}',
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: HeurekaTokens.surface,
        border: Border.all(color: HeurekaTokens.line),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var index = 0; index < steps.length; index++) ...[
            Row(
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: index == steps.length - 1
                        ? HeurekaTokens.warm
                        : HeurekaTokens.accent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    steps[index],
                    style: const TextStyle(
                      color: HeurekaTokens.inkSoft,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            if (index < steps.length - 1) const SizedBox(height: 8),
          ],
          if (family.length > 1) ...[
            const SizedBox(height: 12),
            const Divider(height: 1, color: HeurekaTokens.line),
            const SizedBox(height: 10),
            Text(
              strings.savedBranchesHeading,
              style: const TextStyle(
                color: HeurekaTokens.inkFaint,
                fontSize: 10,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: family
                  .map((member) {
                    final active = member.id == discovery.id;
                    final gen = member.lineage?.generation ?? 1;
                    final localizedMember = contentL10n.localizeDiscovery(
                      member,
                      lang,
                    );
                    return ChoiceChip(
                      key: Key('dna-branch-${member.id}'),
                      label: Text(
                        'Gen $gen · ${localizedMember.title}',
                        style: TextStyle(
                          fontSize: 12,
                          color: active ? Colors.white : HeurekaTokens.ink,
                          fontWeight: active
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
                      selected: active,
                      selectedColor: HeurekaTokens.ink,
                      checkmarkColor: Colors.white,
                      backgroundColor: Colors.white,
                      side: BorderSide(
                        color: active ? HeurekaTokens.ink : HeurekaTokens.line,
                      ),
                      onSelected: (_) => onSelectNode(member),
                    );
                  })
                  .toList(growable: false),
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailSectionLabel extends StatelessWidget {
  const _DetailSectionLabel(this.label);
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

class _DetailPill extends StatelessWidget {
  const _DetailPill({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: HeurekaTokens.surface,
      border: Border.all(color: HeurekaTokens.line),
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      label,
      style: const TextStyle(color: HeurekaTokens.inkSoft, fontSize: 12),
    ),
  );
}
