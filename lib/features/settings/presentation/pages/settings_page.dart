import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/universe_theme.dart';
import '../../../../core/l10n/sky_content_l10n.dart';
import '../../../../core/l10n/sky_locale.dart';
import '../../../../core/l10n/sky_strings.dart';
import '../../../../core/providers/feedback_provider.dart';
import '../../../../core/providers/preferences_provider.dart';
import '../../../universe/data/repositories/universe_sync_service.dart';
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
  bool _showPastSignals = false;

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

  Future<void> _selectLanguage(SkyLocalePreference preference) async {
    ref.read(skyLocalePreferenceProvider.notifier).setPreference(preference);
    unawaited(
      ref
          .read(appPreferencesRepositoryProvider)
          .setLocaleCode(preference.storageCode)
          .catchError((_) {}),
    );
    ref.read(feedbackServiceProvider).tapCloud();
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
    final wasActive = ref.read(activeEventIdsProvider).contains(event.id);
    ref.read(activeEventIdsProvider.notifier).toggleEvent(event.id);
    if (wasActive) {
      ref.read(dismissedEventIdsProvider.notifier).markDismissed(event.id);
    } else {
      ref.read(dismissedEventIdsProvider.notifier).clearDismissed(event.id);
    }
    final updated = ref.read(activeEventIdsProvider);
    final updatedDismissed = ref.read(dismissedEventIdsProvider);
    final prefs = ref.read(appPreferencesRepositoryProvider);
    await prefs.setActiveEventIds(updated);
    await prefs.setDismissedEventIds(updatedDismissed);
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

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(skyStringsProvider);
    final lang = ref.watch(skyLanguageProvider);
    final localePref = ref.watch(skyLocalePreferenceProvider);
    final contentL10n =
        ref.watch(skyContentL10nProvider).asData?.value ?? SkyContentL10n.empty;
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
            colors: [Color(0xFFD9ECF2), Color(0xFFF3F8FA), HeurekaTokens.paper],
            stops: [0.0, 0.34, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 20, 6),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: strings.backToSkyTooltip,
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.settingsEyebrow,
                            style: const TextStyle(
                              color: HeurekaTokens.inkFaint,
                              fontSize: 10,
                              letterSpacing: 2.0,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            strings.settingsHeading,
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
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 44),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── Language Segmented Bar ────────────────────────
                          _SettingsLabel(strings.sectionLanguage),
                          const SizedBox(height: 10),
                          _LanguageSegmentedBar(
                            preference: localePref,
                            strings: strings,
                            onSelect: (pref) =>
                                unawaited(_selectLanguage(pref)),
                          ),
                          const SizedBox(height: 24),

                          // ── Universe Packs & World Events ─────────────────
                          _SettingsLabel(strings.sectionUniversePack),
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
                            error: (_, _) => Text(strings.packLoadError),
                            data: (manifest) {
                              final currentId =
                                  activePackId ?? manifest.defaultPackId;
                              final visiblePacks = manifest.packs
                                  .where(
                                    (p) =>
                                        p.schemaVersion >= 2 && !p.isDeltaPack,
                                  )
                                  .toList(growable: false);
                              final sorted = manifest.sortedEvents;
                              final latestDailyId =
                                  manifest.latestDailyEvent?.id;
                              final featuredEvents = <WorldEvent>[];
                              final pastDailyEvents = <WorldEvent>[];
                              for (final event in sorted) {
                                final isPastDaily =
                                    event.kind == WorldEventKind.dailyDrop &&
                                    event.id != latestDailyId &&
                                    !activeEventIds.contains(event.id);
                                if (isPastDaily) {
                                  pastDailyEvents.add(event);
                                } else {
                                  featuredEvents.add(event);
                                }
                              }

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  for (final pack in visiblePacks) ...[
                                    _PackCard(
                                      key: Key('pack-option-${pack.id}'),
                                      entry: pack,
                                      title: contentL10n.packName(pack, lang),
                                      description: contentL10n.packDescription(
                                        pack,
                                        lang,
                                      ),
                                      strings: strings,
                                      selected: pack.id == currentId,
                                      onTap: () => unawaited(_selectPack(pack)),
                                    ),
                                    const SizedBox(height: 10),
                                  ],
                                  if (sorted.isNotEmpty) ...[
                                    const SizedBox(height: 16),
                                    _SettingsLabel(strings.sectionWorldEvents),
                                    const SizedBox(height: 10),
                                    for (final event in featuredEvents) ...[
                                      _WorldEventCard(
                                        key: Key('world-event-${event.id}'),
                                        event: event,
                                        title: contentL10n.eventTitle(
                                          event,
                                          lang,
                                        ),
                                        subtitle: contentL10n.eventSubtitle(
                                          event,
                                          lang,
                                        ),
                                        isLatestDaily:
                                            event.id == latestDailyId,
                                        strings: strings,
                                        active: activeEventIds.contains(
                                          event.id,
                                        ),
                                        onToggle: () =>
                                            unawaited(_toggleWorldEvent(event)),
                                      ),
                                      const SizedBox(height: 10),
                                    ],
                                    if (pastDailyEvents.isNotEmpty) ...[
                                      InkWell(
                                        key: const Key(
                                          'toggle-past-daily-signals',
                                        ),
                                        borderRadius: BorderRadius.circular(14),
                                        onTap: () => setState(
                                          () => _showPastSignals =
                                              !_showPastSignals,
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 8,
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                _showPastSignals
                                                    ? Icons
                                                          .keyboard_arrow_up_rounded
                                                    : Icons
                                                          .keyboard_arrow_down_rounded,
                                                size: 18,
                                                color: HeurekaTokens.inkFaint,
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                _showPastSignals
                                                    ? strings
                                                          .olderSignalsCollapse
                                                    : '${strings.olderSignalsExpand} (${pastDailyEvents.length})',
                                                style: const TextStyle(
                                                  color: HeurekaTokens.inkSoft,
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      if (_showPastSignals) ...[
                                        const SizedBox(height: 4),
                                        for (final event
                                            in pastDailyEvents) ...[
                                          _WorldEventCard(
                                            key: Key('world-event-${event.id}'),
                                            event: event,
                                            title: contentL10n.eventTitle(
                                              event,
                                              lang,
                                            ),
                                            subtitle: contentL10n.eventSubtitle(
                                              event,
                                              lang,
                                            ),
                                            isLatestDaily: false,
                                            strings: strings,
                                            active: activeEventIds.contains(
                                              event.id,
                                            ),
                                            onToggle: () => unawaited(
                                              _toggleWorldEvent(event),
                                            ),
                                          ),
                                          const SizedBox(height: 10),
                                        ],
                                      ],
                                    ],
                                  ],
                                ],
                              );
                            },
                          ),

                          const SizedBox(height: 22),

                          // ── Sky Mood & Personal Taste ─────────────────────
                          _SettingsLabel(strings.sectionSkyMood),
                          const SizedBox(height: 10),
                          _EditorialCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 8,
                                  children: SkyMood.values
                                      .map((mood) {
                                        final selected = mood == activeMood;
                                        return ChoiceChip(
                                          key: Key('mood-${mood.name}'),
                                          showCheckmark: false,
                                          materialTapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                          visualDensity: VisualDensity.compact,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 5,
                                          ),
                                          labelPadding: EdgeInsets.zero,
                                          label: Text(
                                            strings.moodLabel(mood),
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: selected
                                                  ? Colors.white
                                                  : HeurekaTokens.ink,
                                            ),
                                          ),
                                          selected: selected,
                                          selectedColor: HeurekaTokens.ink,
                                          backgroundColor: Colors.white,
                                          side: BorderSide(
                                            color: selected
                                                ? HeurekaTokens.ink
                                                : HeurekaTokens.line,
                                          ),
                                          onSelected: (_) => _selectMood(mood),
                                        );
                                      })
                                      .toList(growable: false),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  strings.moodSubtitle(activeMood),
                                  style: const TextStyle(
                                    color: HeurekaTokens.inkSoft,
                                    fontSize: 12.5,
                                    height: 1.45,
                                  ),
                                ),
                                const SizedBox(height: 14),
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
                                            ? strings.tasteEmptyHint
                                            : strings.tasteResonanceLine(
                                                dominantCategories,
                                                tasteTracker.signalCount,
                                              ),
                                        key: const Key('taste-resonance'),
                                        style: const TextStyle(
                                          color: HeurekaTokens.inkFaint,
                                          fontSize: 12,
                                          height: 1.4,
                                        ),
                                      ),
                                    ),
                                    if (tasteTracker.hasSignals ||
                                        activeMood != SkyMood.open)
                                      TextButton(
                                        key: const Key('reset-taste'),
                                        onPressed: _resetTaste,
                                        child: Text(strings.resetLabel),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 22),

                          // ── Feel & Feedback ───────────────────────────────
                          _SettingsLabel(strings.sectionFeelFeedback),
                          const SizedBox(height: 10),
                          _EditorialCard(
                            padding: EdgeInsets.zero,
                            child: Column(
                              children: [
                                SwitchListTile.adaptive(
                                  key: const Key('toggle-haptics'),
                                  value: _haptics,
                                  onChanged: _loadedPrefs
                                      ? _toggleHaptics
                                      : null,
                                  secondary: const _RowGlyph(
                                    icon: Icons.touch_app_outlined,
                                  ),
                                  title: Text(
                                    strings.hapticsTitle,
                                    style: const TextStyle(
                                      color: HeurekaTokens.ink,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14.5,
                                    ),
                                  ),
                                  subtitle: Text(
                                    strings.hapticsSubtitle,
                                    style: const TextStyle(
                                      color: HeurekaTokens.inkSoft,
                                      fontSize: 12,
                                    ),
                                  ),
                                  activeThumbColor: HeurekaTokens.ink,
                                ),
                                const Divider(
                                  height: 1,
                                  indent: 60,
                                  endIndent: 16,
                                  color: HeurekaTokens.line,
                                ),
                                SwitchListTile.adaptive(
                                  key: const Key('toggle-sound'),
                                  value: _sound,
                                  onChanged: _loadedPrefs ? _toggleSound : null,
                                  secondary: const _RowGlyph(
                                    icon: Icons.graphic_eq_rounded,
                                  ),
                                  title: Text(
                                    strings.soundTitle,
                                    style: const TextStyle(
                                      color: HeurekaTokens.ink,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14.5,
                                    ),
                                  ),
                                  subtitle: Text(
                                    strings.soundSubtitle,
                                    style: const TextStyle(
                                      color: HeurekaTokens.inkSoft,
                                      fontSize: 12,
                                    ),
                                  ),
                                  activeThumbColor: HeurekaTokens.ink,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 22),

                          // ── Sky Session Actions ───────────────────────────
                          _SettingsLabel(strings.sectionSkySession),
                          const SizedBox(height: 10),
                          _EditorialCard(
                            padding: EdgeInsets.zero,
                            child: Column(
                              children: [
                                ListTile(
                                  key: const Key('refresh-sky'),
                                  onTap: _refreshSky,
                                  leading: const _RowGlyph(
                                    icon: Icons.refresh_rounded,
                                  ),
                                  title: Text(
                                    strings.refreshSkyLabel,
                                    style: const TextStyle(
                                      color: HeurekaTokens.ink,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14.5,
                                    ),
                                  ),
                                  subtitle: Text(
                                    strings.refreshSkyHint,
                                    style: const TextStyle(
                                      color: HeurekaTokens.inkSoft,
                                      fontSize: 12,
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right_rounded,
                                    size: 20,
                                    color: HeurekaTokens.inkFaint,
                                  ),
                                ),
                                const Divider(
                                  height: 1,
                                  indent: 60,
                                  endIndent: 16,
                                  color: HeurekaTokens.line,
                                ),
                                ListTile(
                                  key: const Key('replay-sky-guide'),
                                  onTap: () => unawaited(_replaySkyGuide()),
                                  leading: const _RowGlyph(
                                    icon: Icons.auto_awesome_outlined,
                                  ),
                                  title: Text(
                                    strings.replayGuideLabel,
                                    style: const TextStyle(
                                      color: HeurekaTokens.ink,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14.5,
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right_rounded,
                                    size: 20,
                                    color: HeurekaTokens.inkFaint,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 22),

                          // ── Living Universe Sync Strip ────────────────────
                          _SettingsLabel(strings.sectionLiveSync),
                          const SizedBox(height: 10),
                          _EditorialCard(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: remoteConfigured
                                        ? HeurekaTokens.accentDeep
                                        : HeurekaTokens.inkFaint,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    syncReport?.message ??
                                        (remoteConfigured
                                            ? strings.syncConnectedDefault
                                            : strings.syncOfflineDefault),
                                    style: const TextStyle(
                                      color: HeurekaTokens.inkSoft,
                                      fontSize: 12.5,
                                      height: 1.35,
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
                                      _syncing
                                          ? strings.syncingLabel
                                          : strings.syncNowLabel,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 22),
                          const Center(
                            child: Text(
                              'HEUREKA · v1.0.0',
                              style: TextStyle(
                                color: HeurekaTokens.inkFaint,
                                fontSize: 11,
                                letterSpacing: 1.6,
                                fontWeight: FontWeight.w600,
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

class _LanguageSegmentedBar extends StatelessWidget {
  const _LanguageSegmentedBar({
    required this.preference,
    required this.strings,
    required this.onSelect,
  });

  final SkyLocalePreference preference;
  final SkyStrings strings;
  final ValueChanged<SkyLocalePreference> onSelect;

  @override
  Widget build(BuildContext context) {
    final items = [
      (SkyLocalePreference.system, strings.langAuto, const Key('lang-system')),
      (SkyLocalePreference.ko, strings.langKo, const Key('lang-ko')),
      (SkyLocalePreference.en, strings.langEn, const Key('lang-en')),
    ];
    return _EditorialCard(
      padding: const EdgeInsets.all(5),
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: GestureDetector(
                key: item.$3,
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelect(item.$1),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: preference == item.$1
                        ? HeurekaTokens.ink
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Text(
                    item.$2,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: preference == item.$1
                          ? Colors.white
                          : HeurekaTokens.inkSoft,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _EditorialCard extends StatelessWidget {
  const _EditorialCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0B1B2632),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.white.withValues(alpha: 0.84),
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: Colors.white),
          borderRadius: BorderRadius.circular(20),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class _RowGlyph extends StatelessWidget {
  const _RowGlyph({required this.icon});
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: HeurekaTokens.surface,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(icon, size: 17, color: HeurekaTokens.inkSoft),
    );
  }
}

class _WorldEventCard extends StatelessWidget {
  const _WorldEventCard({
    super.key,
    required this.event,
    required this.title,
    required this.subtitle,
    required this.isLatestDaily,
    required this.strings,
    required this.active,
    required this.onToggle,
  });

  final WorldEvent event;
  final String title;
  final String subtitle;
  final bool isLatestDaily;
  final SkyStrings strings;
  final bool active;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final badge = active
        ? strings.activeLayerBadge
        : isLatestDaily
        ? strings.todaySignalBadge
        : event.kind == WorldEventKind.dailyDrop
        ? strings.dailyDropBadge
        : strings.worldEventBadge;

    return Material(
      color: active
          ? HeurekaTokens.warm.withValues(alpha: 0.14)
          : Colors.white.withValues(alpha: 0.84),
      shape: RoundedRectangleBorder(
        side: BorderSide(
          color: active
              ? HeurekaTokens.warm.withValues(alpha: 0.62)
              : Colors.white,
          width: active ? 1.4 : 1,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onToggle,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (isLatestDaily || active) ...[
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: HeurekaTokens.warm,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Text(
                          badge,
                          style: TextStyle(
                            color: active || isLatestDaily
                                ? HeurekaTokens.ink
                                : HeurekaTokens.inkFaint,
                            fontSize: 10,
                            letterSpacing: 1.3,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      title,
                      style: const TextStyle(
                        color: HeurekaTokens.ink,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: HeurekaTokens.inkSoft,
                        fontSize: 12.5,
                        height: 1.42,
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
    required this.title,
    required this.description,
    required this.strings,
    required this.selected,
    required this.onTap,
  });

  final PackManifestEntry entry;
  final String title;
  final String description;
  final SkyStrings strings;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final kindBadge = entry.kind == PackKind.theme
        ? strings.themePackBadge
        : strings.corePackBadge;
    return Material(
      color: Colors.white.withValues(alpha: selected ? 0.96 : 0.78),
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
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    entry.kind == PackKind.theme
                        ? Icons.nights_stay_outlined
                        : Icons.public_rounded,
                    size: 14,
                    color: selected
                        ? HeurekaTokens.accentDeep
                        : HeurekaTokens.inkFaint,
                  ),
                  const SizedBox(width: 6),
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
                title,
                style: const TextStyle(
                  color: HeurekaTokens.ink,
                  fontSize: 17.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                description,
                style: const TextStyle(
                  color: HeurekaTokens.inkSoft,
                  fontSize: 13,
                  height: 1.45,
                ),
              ),
              if (entry.atomCount != null && entry.discoveryCount != null) ...[
                const SizedBox(height: 10),
                Text(
                  strings.packStats(entry.atomCount!, entry.discoveryCount!),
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
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 4),
    child: Text(
      label,
      style: const TextStyle(
        color: HeurekaTokens.inkFaint,
        fontSize: 11,
        letterSpacing: 1.4,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
