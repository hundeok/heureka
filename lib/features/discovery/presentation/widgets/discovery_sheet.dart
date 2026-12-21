import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/universe_theme.dart';
import '../../../../core/providers/feedback_provider.dart';
import '../../../../core/widgets/sky_dismissible_sheet.dart';
import '../../../constellation/presentation/providers/constellation_provider.dart';
import '../../../universe/domain/entities/discovery.dart';
import '../../../universe/domain/entities/discovery_lineage.dart';
import '../../../universe/presentation/providers/universe_provider.dart';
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
  late final List<Discovery> _evolutionStack;

  Discovery get _active => _evolutionStack.last;

  @override
  void initState() {
    super.initState();
    _evolutionStack = [widget.discovery];
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  String _scoreLabel(double score) {
    if (score >= 0.78) return 'High';
    if (score >= 0.48) return 'Medium';
    return 'Grounded';
  }

  String _originEyebrow(Discovery discovery) {
    final gen = discovery.lineage?.generation ?? 1;
    return switch (discovery.originType) {
      DiscoveryOriginType.curated => 'A DISCOVERY EMERGED',
      DiscoveryOriginType.synthesized => 'SYNTHESIZED SPARK',
      DiscoveryOriginType.mutated => 'MUTATION · GEN $gen',
    };
  }

  void _applyMutation(DiscoveryMutation mutation) {
    final derived = _active.deriveMutation(mutation);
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
    // Persist the full in-sheet evolution ancestry so Idea DNA lineage is complete.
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
    final discovery = _active;
    final screen = MediaQuery.sizeOf(context);
    final wide = screen.width >= 700;
    final canStepBack = _evolutionStack.length > 1;
    final repo = ref.read(universeRepositoryProvider);
    final ingredientLabels = discovery.atomIds
        .map((id) => repo.atomById(id)?.label ?? id.replaceAll('_', ' '))
        .toList(growable: false);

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
                              child: Text(
                                _originEyebrow(discovery),
                                style: const TextStyle(
                                  color: HeurekaTokens.inkFaint,
                                  fontSize: 11,
                                  letterSpacing: 1.6,
                                  fontWeight: FontWeight.w700,
                                ),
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
                              tooltip: 'Share Sky Poster Card',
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
                              tooltip: 'Close',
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
                            child: Column(
                              key: ValueKey<String>(discovery.id),
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  discovery.title,
                                  key: const Key('discovery-title'),
                                  style: TextStyle(
                                    color: HeurekaTokens.ink,
                                    fontSize: wide ? 36 : 30,
                                    height: 1.08,
                                    letterSpacing: -0.8,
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
                                    height: 1.5,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                const SizedBox(height: 22),
                                Wrap(
                                  spacing: 18,
                                  runSpacing: 8,
                                  children: [
                                    _Score(
                                      label: 'Novelty',
                                      value: _scoreLabel(
                                        discovery.noveltyScore,
                                      ),
                                    ),
                                    _Score(
                                      label: 'Feasibility',
                                      value: _scoreLabel(
                                        discovery.feasibilityScore,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 26),
                                const _SectionLabel('WHY IT HOLDS TOGETHER'),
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
                                  const _SectionLabel('MUTATE THIS SPARK'),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: discovery.mutations
                                        .map(
                                          (mutation) => ActionChip(
                                            key: Key(
                                              'mutate-chip-${mutation.axis.name}',
                                            ),
                                            avatar: const Icon(
                                              Icons.auto_awesome_rounded,
                                              size: 15,
                                              color: HeurekaTokens.warm,
                                            ),
                                            label: Text(
                                              mutation.label,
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
                                            onPressed: () =>
                                                _applyMutation(mutation),
                                          ),
                                        )
                                        .toList(growable: false),
                                  ),
                                ],
                                if (discovery.possibleForms.isNotEmpty) ...[
                                  const SizedBox(height: 24),
                                  const _SectionLabel('POSSIBLE FORMS'),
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
                                        (tag) =>
                                            _Pill(label: '#$tag', quiet: true),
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
                              label: const Text(
                                'Send to Sky',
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
                            label: const Text(
                              'Save',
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
