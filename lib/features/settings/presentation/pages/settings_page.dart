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
        final refreshed = await ref.read(packManifestProvider.future);
        if (!mounted) return;
        final latestDaily = refreshed.latestDailyEvent;
        final currentActive = ref.read(activeEventIdsProvider);
        final dismissed = ref.read(dismissedEventIdsProvider);
        if (latestDaily != null &&
            !dismissed.contains(latestDaily.id) &&
            !currentActive.contains(latestDaily.id)) {
          final nextActive = {...currentActive, latestDaily.id};
          ref.read(activeEventIdsProvider.notifier).setEvents(nextActive);
          unawaited(
            ref
                .read(appPreferencesRepositoryProvider)
                .setActiveEventIds(nextActive)
                .catchError((_) {}),
          );
        }
      }
      if (report.downloadedPackIds.isNotEmpty) {
        ref.invalidate(universePackProvider);
        ref.read(universeSessionProvider.notifier).resetSession();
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
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── 1. Universe Packs & Live Layers ───────────────
                          _SettingsLabel(strings.sectionUniversePack),
                          const SizedBox(height: 8),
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
                                  _EditorialCard(
                                    padding: EdgeInsets.zero,
                                    child: Column(
                                      children: [
                                        for (
                                          var i = 0;
                                          i < visiblePacks.length;
                                          i++
                                        ) ...[
                                          if (i > 0)
                                            const Divider(
                                              height: 1,
                                              indent: 58,
                                              endIndent: 16,
                                              color: HeurekaTokens.line,
                                            ),
                                          _PackRow(
                                            key: Key(
                                              'pack-option-${visiblePacks[i].id}',
                                            ),
                                            entry: visiblePacks[i],
                                            title: contentL10n.packName(
                                              visiblePacks[i],
                                              lang,
                                            ),
                                            description: contentL10n
                                                .packDescription(
                                                  visiblePacks[i],
                                                  lang,
                                                ),
                                            selected:
                                                visiblePacks[i].id == currentId,
                                            onTap: () => unawaited(
                                              _selectPack(visiblePacks[i]),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  if (sorted.isNotEmpty) ...[
                                    const SizedBox(height: 12),
                                    _EditorialCard(
                                      padding: EdgeInsets.zero,
                                      child: Column(
                                        children: [
                                          for (
                                            var i = 0;
                                            i < featuredEvents.length;
                                            i++
                                          ) ...[
                                            if (i > 0)
                                              const Divider(
                                                height: 1,
                                                indent: 18,
                                                endIndent: 18,
                                                color: HeurekaTokens.line,
                                              ),
                                            _WorldEventRow(
                                              key: Key(
                                                'world-event-${featuredEvents[i].id}',
                                              ),
                                              event: featuredEvents[i],
                                              title: contentL10n.eventTitle(
                                                featuredEvents[i],
                                                lang,
                                              ),
                                              subtitle: contentL10n
                                                  .eventSubtitle(
                                                    featuredEvents[i],
                                                    lang,
                                                  ),
                                              isLatestDaily:
                                                  featuredEvents[i].id ==
                                                  latestDailyId,
                                              active: activeEventIds.contains(
                                                featuredEvents[i].id,
                                              ),
                                              onToggle: () => unawaited(
                                                _toggleWorldEvent(
                                                  featuredEvents[i],
                                                ),
                                              ),
                                            ),
                                          ],
                                          if (pastDailyEvents.isNotEmpty) ...[
                                            const Divider(
                                              height: 1,
                                              indent: 18,
                                              endIndent: 18,
                                              color: HeurekaTokens.line,
                                            ),
                                            InkWell(
                                              key: const Key(
                                                'toggle-past-daily-signals',
                                              ),
                                              onTap: () => setState(
                                                () => _showPastSignals =
                                                    !_showPastSignals,
                                              ),
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 18,
                                                      vertical: 11,
                                                    ),
                                                child: Row(
                                                  children: [
                                                    Text(
                                                      _showPastSignals
                                                          ? strings
                                                                .olderSignalsCollapse
                                                          : '${strings.olderSignalsExpand} (${pastDailyEvents.length})',
                                                      style: const TextStyle(
                                                        color: HeurekaTokens
                                                            .inkSoft,
                                                        fontSize: 12.5,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                    const Spacer(),
                                                    Icon(
                                                      _showPastSignals
                                                          ? Icons
                                                                .keyboard_arrow_up_rounded
                                                          : Icons
                                                                .keyboard_arrow_down_rounded,
                                                      size: 18,
                                                      color: HeurekaTokens
                                                          .inkFaint,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            if (_showPastSignals)
                                              for (final event
                                                  in pastDailyEvents) ...[
                                                const Divider(
                                                  height: 1,
                                                  indent: 18,
                                                  endIndent: 18,
                                                  color: HeurekaTokens.line,
                                                ),
                                                _WorldEventRow(
                                                  key: Key(
                                                    'world-event-${event.id}',
                                                  ),
                                                  event: event,
                                                  title: contentL10n.eventTitle(
                                                    event,
                                                    lang,
                                                  ),
                                                  subtitle: contentL10n
                                                      .eventSubtitle(
                                                        event,
                                                        lang,
                                                      ),
                                                  isLatestDaily: false,
                                                  active: activeEventIds
                                                      .contains(event.id),
                                                  onToggle: () => unawaited(
                                                    _toggleWorldEvent(event),
                                                  ),
                                                ),
                                              ],
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              );
                            },
                          ),

                          const SizedBox(height: 20),

                          // ── 2. Sky Mood & Personal Taste ──────────────────
                          _SettingsLabel(strings.sectionSkyMood),
                          const SizedBox(height: 8),
                          _EditorialCard(
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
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
                                const SizedBox(height: 10),
                                Text(
                                  strings.moodSubtitle(activeMood),
                                  style: const TextStyle(
                                    color: HeurekaTokens.inkSoft,
                                    fontSize: 12.5,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                const Divider(
                                  height: 1,
                                  color: HeurekaTokens.line,
                                ),
                                const SizedBox(height: 8),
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
                                          fontSize: 11.5,
                                          height: 1.35,
                                        ),
                                      ),
                                    ),
                                    if (tasteTracker.hasSignals ||
                                        activeMood != SkyMood.open)
                                      TextButton(
                                        key: const Key('reset-taste'),
                                        style: TextButton.styleFrom(
                                          visualDensity: VisualDensity.compact,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                        ),
                                        onPressed: _resetTaste,
                                        child: Text(strings.resetLabel),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          // ── 3. Experience (Language, Haptics, Sound) ──────
                          _SettingsLabel(strings.sectionExperience),
                          const SizedBox(height: 8),
                          _EditorialCard(
                            padding: EdgeInsets.zero,
                            child: Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    12,
                                    16,
                                    12,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const _RowGlyph(
                                            icon: Icons.translate_rounded,
                                          ),
                                          const SizedBox(width: 12),
                                          Text(
                                            strings.languageRowLabel,
                                            style: const TextStyle(
                                              color: HeurekaTokens.ink,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      _LanguageSegmentedBar(
                                        preference: localePref,
                                        strings: strings,
                                        onSelect: (pref) =>
                                            unawaited(_selectLanguage(pref)),
                                      ),
                                    ],
                                  ),
                                ),
                                const Divider(
                                  height: 1,
                                  indent: 60,
                                  endIndent: 16,
                                  color: HeurekaTokens.line,
                                ),
                                SwitchListTile.adaptive(
                                  key: const Key('toggle-haptics'),
                                  dense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 2,
                                  ),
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
                                  dense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 2,
                                  ),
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
                                  activeThumbColor: HeurekaTokens.ink,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          // ── 4. Utilities (Refresh, Guide, Live Sync) ──────
                          _SettingsLabel(strings.sectionUtilities),
                          const SizedBox(height: 8),
                          _EditorialCard(
                            padding: EdgeInsets.zero,
                            child: Column(
                              children: [
                                ListTile(
                                  key: const Key('refresh-sky'),
                                  dense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 2,
                                  ),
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
                                  dense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 2,
                                  ),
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
                                const Divider(
                                  height: 1,
                                  indent: 60,
                                  endIndent: 16,
                                  color: HeurekaTokens.line,
                                ),
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    8,
                                    10,
                                    8,
                                  ),
                                  child: Row(
                                    children: [
                                      const _RowGlyph(
                                        icon: Icons.cloud_done_outlined,
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Text(
                                                  strings.liveSyncRowLabel,
                                                  style: const TextStyle(
                                                    color: HeurekaTokens.ink,
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 14.5,
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                Container(
                                                  width: 6,
                                                  height: 6,
                                                  decoration: BoxDecoration(
                                                    color: remoteConfigured
                                                        ? HeurekaTokens
                                                              .accentDeep
                                                        : HeurekaTokens
                                                              .inkFaint,
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 1),
                                            Text(
                                              strings.syncStatusMessage(
                                                syncReport,
                                                remoteConfigured:
                                                    remoteConfigured,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: HeurekaTokens.inkFaint,
                                                fontSize: 11.5,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (remoteConfigured)
                                        TextButton(
                                          key: const Key('sync-now-button'),
                                          style: TextButton.styleFrom(
                                            visualDensity:
                                                VisualDensity.compact,
                                          ),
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
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: HeurekaTokens.surface,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: HeurekaTokens.line.withValues(alpha: 0.7)),
      ),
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
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: preference == item.$1
                        ? HeurekaTokens.ink
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    item.$2,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: preference == item.$1
                          ? Colors.white
                          : HeurekaTokens.inkSoft,
                      fontSize: 12.5,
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
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x091B2632),
            blurRadius: 16,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.white.withValues(alpha: 0.86),
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: Colors.white),
          borderRadius: BorderRadius.circular(18),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class _RowGlyph extends StatelessWidget {
  const _RowGlyph({required this.icon, this.active = false});
  final IconData icon;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: active
            ? HeurekaTokens.accent.withValues(alpha: 0.14)
            : HeurekaTokens.surface,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        icon,
        size: 16.5,
        color: active ? HeurekaTokens.accentDeep : HeurekaTokens.inkSoft,
      ),
    );
  }
}

class _WorldEventRow extends StatelessWidget {
  const _WorldEventRow({
    super.key,
    required this.event,
    required this.title,
    required this.subtitle,
    required this.isLatestDaily,
    required this.active,
    required this.onToggle,
  });

  final WorldEvent event;
  final String title;
  final String subtitle;
  final bool isLatestDaily;
  final bool active;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onToggle,
      child: Container(
        color: active
            ? HeurekaTokens.warm.withValues(alpha: 0.08)
            : Colors.transparent,
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: active || isLatestDaily
                    ? HeurekaTokens.warm.withValues(alpha: 0.18)
                    : HeurekaTokens.surface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                event.kind == WorldEventKind.dailyDrop
                    ? Icons.auto_awesome_rounded
                    : Icons.museum_outlined,
                size: 16,
                color: active || isLatestDaily
                    ? HeurekaTokens.warm
                    : HeurekaTokens.inkSoft,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: HeurekaTokens.ink,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: HeurekaTokens.inkSoft,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Switch.adaptive(
              value: active,
              onChanged: (_) => onToggle(),
              activeThumbColor: HeurekaTokens.ink,
            ),
          ],
        ),
      ),
    );
  }
}

class _PackRow extends StatelessWidget {
  const _PackRow({
    super.key,
    required this.entry,
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  final PackManifestEntry entry;
  final String title;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
        child: Row(
          children: [
            _RowGlyph(
              icon: entry.kind == PackKind.theme
                  ? Icons.nights_stay_outlined
                  : Icons.public_rounded,
              active: selected,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: HeurekaTokens.ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: HeurekaTokens.inkSoft,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Icon(
              selected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 20,
              color: selected ? HeurekaTokens.accentDeep : HeurekaTokens.line,
            ),
          ],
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
