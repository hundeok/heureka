import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/universe_theme.dart';
import '../../../constellation/presentation/providers/constellation_provider.dart';
import '../../../universe/domain/entities/discovery.dart';

class DiscoverySheet extends ConsumerStatefulWidget {
  const DiscoverySheet({
    super.key,
    required this.discovery,
    required this.onClose,
    this.onSaved,
  });

  final Discovery discovery;
  final VoidCallback onClose;
  final VoidCallback? onSaved;

  @override
  ConsumerState<DiscoverySheet> createState() => _DiscoverySheetState();
}

class _DiscoverySheetState extends ConsumerState<DiscoverySheet> {
  bool _saving = false;

  String _scoreLabel(double score) {
    if (score >= 0.78) return 'High';
    if (score >= 0.48) return 'Medium';
    return 'Grounded';
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    await ref
        .read(constellationRepositoryProvider)
        .saveDiscovery(widget.discovery);
    ref.invalidate(savedDiscoveriesProvider);
    if (!mounted) return;
    widget.onSaved?.call();
    unawaited(HapticFeedback.lightImpact());
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final discovery = widget.discovery;
    final screen = MediaQuery.sizeOf(context);
    final wide = screen.width >= 700;
    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: wide ? 680 : double.infinity,
          maxHeight: screen.height * (wide ? 0.84 : 0.92),
        ),
        child: Material(
          color: HeurekaTokens.paper,
          clipBehavior: Clip.antiAlias,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(HeurekaTokens.radiusLarge),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                wide ? 48 : 24,
                12,
                wide ? 48 : 24,
                32,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.flare_rounded,
                        size: 18,
                        color: HeurekaTokens.warm,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'A DISCOVERY EMERGED',
                        style: TextStyle(
                          color: HeurekaTokens.inkFaint,
                          fontSize: 11,
                          letterSpacing: 1.6,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Close',
                        onPressed: widget.onClose,
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    discovery.title,
                    key: const Key('discovery-title'),
                    style: TextStyle(
                      color: HeurekaTokens.ink,
                      fontSize: wide ? 38 : 32,
                      height: 1.08,
                      letterSpacing: -0.8,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    discovery.pitch,
                    key: const Key('discovery-pitch'),
                    style: const TextStyle(
                      color: HeurekaTokens.inkSoft,
                      fontSize: 19,
                      height: 1.5,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Wrap(
                    spacing: 18,
                    runSpacing: 8,
                    children: [
                      _Score(
                        label: 'Novelty',
                        value: _scoreLabel(discovery.noveltyScore),
                      ),
                      _Score(
                        label: 'Feasibility',
                        value: _scoreLabel(discovery.feasibilityScore),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  const _SectionLabel('WHY IT HOLDS TOGETHER'),
                  const SizedBox(height: 10),
                  Text(
                    discovery.whyItWorks,
                    key: const Key('discovery-why'),
                    style: const TextStyle(
                      color: HeurekaTokens.inkSoft,
                      fontSize: 16,
                      height: 1.65,
                    ),
                  ),
                  if (discovery.possibleForms.isNotEmpty) ...[
                    const SizedBox(height: 28),
                    const _SectionLabel('POSSIBLE FORMS'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: discovery.possibleForms
                          .map((form) => _Pill(label: form))
                          .toList(),
                    ),
                  ],
                  const SizedBox(height: 22),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: discovery.tags
                        .map((tag) => _Pill(label: '#$tag', quiet: true))
                        .toList(),
                  ),
                  const SizedBox(height: 36),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: null,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 54),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: const Text('Make it · Later'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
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
                              : const Icon(Icons.add_rounded),
                          label: const Text('Save to Constellation'),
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
