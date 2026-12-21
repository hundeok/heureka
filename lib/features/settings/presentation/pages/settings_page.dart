import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/universe_theme.dart';
import '../../../../core/providers/feedback_provider.dart';
import '../../../../core/providers/preferences_provider.dart';
import '../../../universe/data/repositories/universe_sync_service.dart';
import '../../../universe/domain/entities/idea_atom.dart';
import '../../../universe/domain/entities/pack_manifest.dart';
import '../../../universe/domain/entities/world_event.dart';
import '../../../universe/domain/services/taste_profile_tracker.dart';
import '../../../universe/presentation/providers/universe_provider.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  bool _haptics = true;
  bool _sound = true;
  bool _loadedPrefs = false;
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadPreferences());
  }

  Future<void> _loadPreferences() async {
    final prefs = ref.read(appPreferencesRepositoryProvider);
    final haptics = await prefs.isHapticsEnabled();
    final sound = await prefs.isSoundEnabled();
    if (!mounted) return;
    setState(() {
      _haptics = haptics;
      _sound = sound;
      _loadedPrefs = true;
    });
  }

  Future<void> _selectPack(PackManifestEntry entry) async {
    await ref.read(appPreferencesRepositoryProvider).setActivePackId(entry.id);
    ref.read(activePackIdProvider.notifier).selectPack(entry.id);
    ref.read(universeSessionProvider.notifier).resetSession();
    ref.read(feedbackServiceProvider).keepOrbit();
    if (!mounted) return;
    context.pop();
  }

  Future<void> _toggleWorldEvent(WorldEvent event) async {
    ref.read(activeEventIdsProvider.notifier).toggleEvent(event.id);
    final updated = ref.read(activeEventIdsProvider);
    await ref.read(appPreferencesRepositoryProvider).setActiveEventIds(updated);
    ref.read(universeSessionProvider.notifier).resetSession();
    ref.read(feedbackServiceProvider).keepOrbit();
  }

  Future<void> _syncLivingUniverse() async {
    if (_syncing) return;
    setState(() => _syncing = true);
    try {
      final report = await ref.read(universeSyncServiceProvider).syncNow();
      if (!mounted) return;
      ref.read(syncStatusProvider.notifier).setReport(report);
      if (report.outcome == SyncOutcome.synced ||
          report.outcome == SyncOutcome.upToDate) {
        ref.invalidate(packManifestProvider);
      }
      if (report.downloadedPackIds.isNotEmpty) {
        ref.invalidate(universePackProvider);
      }
      ref.read(feedbackServiceProvider).tapCloud();
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  Future<void> _toggleHaptics(bool value) async {
    setState(() => _haptics = value);
    await ref.read(appPreferencesRepositoryProvider).setHapticsEnabled(value);
    ref.read(feedbackServiceProvider).configure(hapticsEnabled: value);
    if (value) ref.read(feedbackServiceProvider).grabCloud();
  }

  Future<void> _toggleSound(bool value) async {
    setState(() => _sound = value);
    await ref.read(appPreferencesRepositoryProvider).setSoundEnabled(value);
    ref.read(feedbackServiceProvider).configure(soundEnabled: value);
    if (value) ref.read(feedbackServiceProvider).tapCloud();
  }

  void _refreshSky() {
    ref.read(universeSessionProvider.notifier).resetSession();
    ref.read(feedbackServiceProvider).keepOrbit();
    context.pop();
  }

  Future<void> _replaySkyGuide() async {
    await ref
        .read(appPreferencesRepositoryProvider)
        .setOnboardingCompleted(false);
    ref.read(skyOnboardingProvider.notifier).replay();
    ref.read(feedbackServiceProvider).tapCloud();
    if (mounted) context.pop();
  }

  void _selectMood(SkyMood mood) {
    ref.read(tasteTrackerProvider).setMood(mood);
    ref.read(activeMoodProvider.notifier).selectMood(mood);
    ref.read(universeSessionProvider.notifier).resetSession();
    ref.read(feedbackServiceProvider).tapCloud();
  }

  void _resetTaste() {
    ref.read(tasteTrackerProvider).reset(keepMood: false);
    ref.read(activeMoodProvider.notifier).selectMood(SkyMood.open);
    ref.read(universeSessionProvider.notifier).resetSession();
    ref.read(feedbackServiceProvider).grabCloud();
  }

  String _formatCategoryName(IdeaCategory category) {
    return switch (category) {
      IdeaCategory.visualMotif => 'Visual Motif',
      IdeaCategory.businessModel => 'Business Model',
      _ => '${category.name[0].toUpperCase()}${category.name.substring(1)}',
    };
  }

  @override
  Widget build(BuildContext context) {
    final manifestAsync = ref.watch(packManifestProvider);
    final activePackId = ref.watch(activePackIdProvider);
    final activeEventIds = ref.watch(activeEventIdsProvider);
    final activeMood = ref.watch(activeMoodProvider);
    ref.watch(tasteRevisionProvider);
    final tasteTracker = ref.read(tasteTrackerProvider);
    final dominantCategories = tasteTracker.dominantCategories();
    final syncReport = ref.watch(syncStatusProvider);
    final remoteConfigured = ref
        .watch(liveUniverseConfigProvider)
        .isRemoteConfigured;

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
                            'SETTINGS',
                            style: TextStyle(
                              color: HeurekaTokens.inkFaint,
                              fontSize: 10,
                              letterSpacing: 1.8,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Shape your sky',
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
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 44),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _SettingsLabel('UNIVERSE PACK'),
                          const SizedBox(height: 10),
                          manifestAsync.when(
                            loading: () => const Padding(
                              padding: EdgeInsets.all(20),
                              child: Center(
                                child: SizedBox.square(
                                  dimension: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 1.5,
                                    color: HeurekaTokens.accent,
                                  ),
                                ),
                              ),
                            ),
                            error: (_, _) => const Text(
                              'Universe packs could not be loaded.',
                            ),
                            data: (manifest) {
                              final currentId =
                                  activePackId ?? manifest.defaultPackId;
                              final visiblePacks = manifest.packs
                                  .where(
                                    (p) =>
                                        p.schemaVersion >= 2 && !p.isDeltaPack,
                                  )
                                  .toList(growable: false);
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  for (final pack in visiblePacks) ...[
                                    _PackCard(
                                      key: Key('pack-option-${pack.id}'),
                                      entry: pack,
                                      selected: pack.id == currentId,
                                      onTap: () => _selectPack(pack),
                                    ),
                                    const SizedBox(height: 12),
                                  ],
                                  if (manifest.events.isNotEmpty) ...[
                                    const SizedBox(height: 16),
                                    const _SettingsLabel('WORLD EVENTS'),
                                    const SizedBox(height: 10),
                                    for (final event in manifest.events) ...[
                                      _WorldEventCard(
                                        key: Key('world-event-${event.id}'),
                                        event: event,
                                        active: activeEventIds.contains(
                                          event.id,
                                        ),
                                        onToggle: () =>
                                            _toggleWorldEvent(event),
                                      ),
                                      const SizedBox(height: 12),
                                    ],
                                  ],
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: 20),
                          const _SettingsLabel('SKY MOOD & PERSONAL UNIVERSE'),
                          const SizedBox(height: 10),
                          Material(
                            color: Colors.white.withValues(alpha: 0.78),
                            shape: RoundedRectangleBorder(
                              side: const BorderSide(color: Colors.white),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: SkyMood.values
                                        .map((mood) {
                                          final selected = mood == activeMood;
                                          return ChoiceChip(
                                            key: Key('mood-${mood.name}'),
                                            label: Text(
                                              mood.label,
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w600,
                                                color: selected
                                                    ? Colors.white
                                                    : HeurekaTokens.ink,
                                              ),
                                            ),
                                            selected: selected,
                                            selectedColor: HeurekaTokens.ink,
                                            checkmarkColor: Colors.white,
                                            backgroundColor: Colors.white,
                                            side: BorderSide(
                                              color: selected
                                                  ? HeurekaTokens.ink
                                                  : HeurekaTokens.line,
                                            ),
                                            onSelected: (_) =>
                                                _selectMood(mood),
                                          );
                                        })
                                        .toList(growable: false),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    activeMood.subtitle,
                                    style: const TextStyle(
                                      color: HeurekaTokens.inkSoft,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  const Divider(
                                    height: 1,
                                    color: HeurekaTokens.line,
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          dominantCategories.isEmpty
                                              ? 'Your sky adapts quietly as you tap, collide, and keep (60/25/15).'
                                              : 'Resonance: ${dominantCategories.map(_formatCategoryName).join(' · ')} (${tasteTracker.signalCount} signals)',
                                          key: const Key('taste-resonance'),
                                          style: const TextStyle(
                                            color: HeurekaTokens.inkFaint,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                      if (tasteTracker.hasSignals ||
                                          activeMood != SkyMood.open)
                                        TextButton(
                                          key: const Key('reset-taste'),
                                          onPressed: _resetTaste,
                                          child: const Text('Reset'),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          const _SettingsLabel('FEEL & FEEDBACK'),
                          const SizedBox(height: 10),
                          Material(
                            color: Colors.white.withValues(alpha: 0.78),
                            shape: RoundedRectangleBorder(
                              side: const BorderSide(color: Colors.white),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              children: [
                                SwitchListTile.adaptive(
                                  key: const Key('toggle-haptics'),
                                  value: _haptics,
                                  onChanged: _loadedPrefs
                                      ? _toggleHaptics
                                      : null,
                                  title: const Text(
                                    'Tactile Haptics',
                                    style: TextStyle(
                                      color: HeurekaTokens.ink,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                    ),
                                  ),
                                  subtitle: const Text(
                                    'Subtle taps on cloud expansion and collision',
                                    style: TextStyle(
                                      color: HeurekaTokens.inkSoft,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                  activeThumbColor: HeurekaTokens.ink,
                                ),
                                const Divider(
                                  height: 1,
                                  indent: 16,
                                  endIndent: 16,
                                  color: HeurekaTokens.line,
                                ),
                                SwitchListTile.adaptive(
                                  key: const Key('toggle-sound'),
                                  value: _sound,
                                  onChanged: _loadedPrefs ? _toggleSound : null,
                                  title: const Text(
                                    'Subtle Sound',
                                    style: TextStyle(
                                      color: HeurekaTokens.ink,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                    ),
                                  ),
                                  subtitle: const Text(
                                    'Quiet acoustic resonance on touch and sparks',
                                    style: TextStyle(
                                      color: HeurekaTokens.inkSoft,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                  activeThumbColor: HeurekaTokens.ink,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 28),
                          const _SettingsLabel('SKY SESSION'),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              key: const Key('refresh-sky'),
                              onPressed: _refreshSky,
                              icon: const Icon(Icons.refresh_rounded, size: 18),
                              label: const Text('Refresh the Sky'),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 52),
                                foregroundColor: HeurekaTokens.ink,
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.72,
                                ),
                                side: const BorderSide(color: Colors.white),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Gathers a fresh drifting cluster without affecting your Constellation.',
                            style: TextStyle(
                              color: HeurekaTokens.inkFaint,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              key: const Key('replay-sky-guide'),
                              onPressed: _replaySkyGuide,
                              icon: const Icon(
                                Icons.auto_awesome_outlined,
                                size: 16,
                              ),
                              label: const Text('Replay Sky Guide'),
                              style: TextButton.styleFrom(
                                foregroundColor: HeurekaTokens.inkSoft,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 6,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          const _SettingsLabel('LIVING UNIVERSE SYNC'),
                          const SizedBox(height: 10),
                          Material(
                            color: Colors.white.withValues(alpha: 0.72),
                            shape: RoundedRectangleBorder(
                              side: const BorderSide(color: Colors.white),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 14,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    remoteConfigured
                                        ? Icons.cloud_done_outlined
                                        : Icons.offline_bolt_outlined,
                                    size: 18,
                                    color: HeurekaTokens.accentDeep,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      syncReport?.message ??
                                          (remoteConfigured
                                              ? 'Connected for live daily drops and world events.'
                                              : 'Offline-first mode · Bundled packs & events ready.'),
                                      style: const TextStyle(
                                        color: HeurekaTokens.inkSoft,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ),
                                  if (remoteConfigured)
                                    TextButton(
                                      key: const Key('sync-now-button'),
                                      onPressed: _syncing
                                          ? null
                                          : _syncLivingUniverse,
                                      child: Text(
                                        _syncing ? 'Syncing…' : 'Sync',
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WorldEventCard extends StatelessWidget {
  const _WorldEventCard({
    super.key,
    required this.event,
    required this.active,
    required this.onToggle,
  });

  final WorldEvent event;
  final bool active;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active
          ? HeurekaTokens.warm.withValues(alpha: 0.14)
          : Colors.white.withValues(alpha: 0.74),
      shape: RoundedRectangleBorder(
        side: BorderSide(
          color: active
              ? HeurekaTokens.warm.withValues(alpha: 0.6)
              : Colors.white,
          width: active ? 1.4 : 1,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onToggle,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      active ? 'ACTIVE DELTA LAYER' : 'WORLD EVENT',
                      style: TextStyle(
                        color: active
                            ? HeurekaTokens.ink
                            : HeurekaTokens.inkFaint,
                        fontSize: 10,
                        letterSpacing: 1.4,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      event.title,
                      style: const TextStyle(
                        color: HeurekaTokens.ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      event.subtitle,
                      style: const TextStyle(
                        color: HeurekaTokens.inkSoft,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Switch.adaptive(
                value: active,
                onChanged: (_) => onToggle(),
                activeThumbColor: HeurekaTokens.ink,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PackCard extends StatelessWidget {
  const _PackCard({
    super.key,
    required this.entry,
    required this.selected,
    required this.onTap,
  });

  final PackManifestEntry entry;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final kindBadge = entry.kind == PackKind.theme ? 'THEME PACK' : 'CORE PACK';
    return Material(
      color: Colors.white.withValues(alpha: selected ? 0.94 : 0.72),
      shape: RoundedRectangleBorder(
        side: BorderSide(
          color: selected ? HeurekaTokens.accent : Colors.white,
          width: selected ? 1.5 : 1,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    kindBadge,
                    style: TextStyle(
                      color: selected
                          ? HeurekaTokens.accentDeep
                          : HeurekaTokens.inkFaint,
                      fontSize: 10,
                      letterSpacing: 1.4,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  if (selected)
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 18,
                      color: HeurekaTokens.accentDeep,
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                entry.name,
                style: const TextStyle(
                  color: HeurekaTokens.ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                entry.description,
                style: const TextStyle(
                  color: HeurekaTokens.inkSoft,
                  fontSize: 13.5,
                  height: 1.45,
                ),
              ),
              if (entry.atomCount != null && entry.discoveryCount != null) ...[
                const SizedBox(height: 12),
                Text(
                  '${entry.atomCount} thoughts · ${entry.discoveryCount} curated sparks',
                  style: const TextStyle(
                    color: HeurekaTokens.inkFaint,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsLabel extends StatelessWidget {
  const _SettingsLabel(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => Text(
    label,
    style: const TextStyle(
      color: HeurekaTokens.inkFaint,
      fontSize: 11,
      letterSpacing: 1.4,
      fontWeight: FontWeight.w700,
    ),
  );
}
