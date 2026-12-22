import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/universe_theme.dart';
import '../../../../core/l10n/sky_locale.dart';
import '../../../../core/l10n/sky_strings.dart';
import '../../../../core/providers/feedback_provider.dart';
import '../../../../core/widgets/sky_dismissible_sheet.dart';
import '../../../universe/domain/entities/discovery.dart';

/// Formats a clean, share-ready text caption for any HEUREKA discovery.
String formatDiscoveryShareText(
  Discovery discovery,
  List<String> ingredientLabels, {
  SkyLanguage language = SkyLanguage.en,
}) {
  final collision = ingredientLabels.join(' ✦ ');
  final forms = discovery.possibleForms.take(3).join(' · ');
  final buffer = StringBuffer()
    ..writeln('✦ ${discovery.title}')
    ..writeln(discovery.pitch);
  if (collision.isNotEmpty) {
    buffer.writeln(
      language.isKorean ? '\n조합된 생각: $collision' : '\nBorn from: $collision',
    );
  }
  if (forms.isNotEmpty) {
    buffer.writeln(
      language.isKorean ? '가능한 형태: $forms' : 'Possible forms: $forms',
    );
  }
  buffer.write(
    language.isKorean ? '\n— HEUREKA에서 발견' : '\n— Discovered in HEUREKA',
  );
  return buffer.toString();
}

/// Presents a serene editorial preview of a 4:5 Shareable Sky Poster Card and
/// exports it as a crisp high-DPI PNG to the native share sheet.
Future<void> showSkyShareCardSheet({
  required BuildContext context,
  required Discovery discovery,
  required List<String> ingredientLabels,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    enableDrag: false,
    backgroundColor: Colors.transparent,
    builder: (context) => SkyShareCardSheet(
      discovery: discovery,
      ingredientLabels: ingredientLabels,
    ),
  );
}

class SkyShareCardSheet extends ConsumerStatefulWidget {
  const SkyShareCardSheet({
    super.key,
    required this.discovery,
    required this.ingredientLabels,
  });

  final Discovery discovery;
  final List<String> ingredientLabels;

  @override
  ConsumerState<SkyShareCardSheet> createState() => _SkyShareCardSheetState();
}

class _SkyShareCardSheetState extends ConsumerState<SkyShareCardSheet> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _posterBoundaryKey = GlobalKey();
  bool _sharing = false;
  bool _copied = false;
  String? _statusMessage;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sharePoster() async {
    if (_sharing) return;
    setState(() {
      _sharing = true;
      _statusMessage = null;
    });

    final lang = ref.read(skyLanguageProvider);
    final strings = ref.read(skyStringsProvider);
    final caption = formatDiscoveryShareText(
      widget.discovery,
      widget.ingredientLabels,
      language: lang,
    );
    var presented = false;

    try {
      final boundary =
          _posterBoundaryKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary != null) {
        final image = await boundary.toImage(pixelRatio: 3.0);
        try {
          final byteData = await image.toByteData(
            format: ui.ImageByteFormat.png,
          );
          if (byteData != null) {
            final bytes = byteData.buffer.asUint8List();
            final slug = widget.discovery.title
                .toLowerCase()
                .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
                .replaceAll(RegExp(r'^_|_$'), '');
            final fileName = 'heureka_${slug.isEmpty ? 'discovery' : slug}.png';
            presented = await ref
                .read(skyShareServiceProvider)
                .sharePosterImage(
                  pngBytes: bytes,
                  fileName: fileName,
                  caption: caption,
                );
          }
        } finally {
          image.dispose();
        }
      }
    } catch (_) {
      presented = false;
    }

    if (!presented) {
      unawaited(Clipboard.setData(ClipboardData(text: caption)));
    }
    ref.read(feedbackServiceProvider).saveDiscovery();
    if (!mounted) return;
    setState(() {
      _sharing = false;
      _copied = !presented;
      _statusMessage = presented
          ? strings.posterReadyMsg
          : strings.posterFallbackCopiedMsg;
    });
  }

  void _copyText() {
    final lang = ref.read(skyLanguageProvider);
    final strings = ref.read(skyStringsProvider);
    final caption = formatDiscoveryShareText(
      widget.discovery,
      widget.ingredientLabels,
      language: lang,
    );
    unawaited(Clipboard.setData(ClipboardData(text: caption)));
    ref.read(feedbackServiceProvider).tapCloud();
    setState(() {
      _copied = true;
      _statusMessage = strings.shareTextCopiedMsg;
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(skyStringsProvider);
    final screen = MediaQuery.sizeOf(context);
    final wide = screen.width >= 700;

    return Align(
      alignment: Alignment.bottomCenter,
      heightFactor: 1.0,
      widthFactor: 1.0,
      child: SkyDismissibleSheet(
        scrollController: _scrollController,
        onDismiss: () => Navigator.of(context).pop(),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: wide ? 560 : double.infinity,
            maxHeight: screen.height * 0.90,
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
                    padding: const EdgeInsets.fromLTRB(24, 12, 16, 4),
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
                              Icons.ios_share_rounded,
                              size: 17,
                              color: HeurekaTokens.accentDeep,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                strings.skyPosterCardTitle,
                                style: const TextStyle(
                                  color: HeurekaTokens.inkFaint,
                                  fontSize: 11,
                                  letterSpacing: 1.6,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: strings.closeShareSheetTooltip,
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
                      padding: const EdgeInsets.fromLTRB(24, 6, 24, 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: (screen.height * 0.46).clamp(
                                  240.0,
                                  340.0,
                                ),
                              ),
                              child: RepaintBoundary(
                                key: _posterBoundaryKey,
                                child: SkySharePosterCard(
                                  discovery: widget.discovery,
                                  ingredientLabels: widget.ingredientLabels,
                                  strings: strings,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: FilledButton.icon(
                                  key: const Key('share-poster-action'),
                                  onPressed: _sharing ? null : _sharePoster,
                                  icon: Icon(
                                    _sharing
                                        ? Icons.hourglass_top_rounded
                                        : Icons.ios_share_rounded,
                                    size: 18,
                                  ),
                                  label: Text(
                                    _sharing
                                        ? strings.preparingPoster
                                        : strings.sharePosterAction,
                                  ),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: HeurekaTokens.ink,
                                    foregroundColor: HeurekaTokens.paper,
                                    minimumSize: const Size(0, 52),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                flex: 2,
                                child: OutlinedButton.icon(
                                  key: const Key('copy-idea-text-action'),
                                  onPressed: _copyText,
                                  icon: Icon(
                                    _copied
                                        ? Icons.check_rounded
                                        : Icons.copy_rounded,
                                    size: 17,
                                  ),
                                  label: Text(
                                    _copied
                                        ? strings.copiedLabel
                                        : strings.copyTextAction,
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: HeurekaTokens.ink,
                                    side: const BorderSide(
                                      color: HeurekaTokens.line,
                                    ),
                                    minimumSize: const Size(0, 52),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (_statusMessage != null) ...[
                            const SizedBox(height: 10),
                            Text(
                              _statusMessage!,
                              key: const Key('share-status-message'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: HeurekaTokens.accentDeep,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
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
    );
  }
}

/// Self-contained 4:5 editorial poster card rendered to high-DPI PNG for social
/// sharing (Instagram, KakaoTalk, Messages, X, AirDrop).
class SkySharePosterCard extends StatelessWidget {
  const SkySharePosterCard({
    super.key,
    required this.discovery,
    required this.ingredientLabels,
    this.strings = SkyStrings.en,
  });

  final Discovery discovery;
  final List<String> ingredientLabels;
  final SkyStrings strings;

  @override
  Widget build(BuildContext context) {
    final eyebrow = strings.posterEyebrow(discovery);

    return AspectRatio(
      aspectRatio: 4 / 5,
      child: FittedBox(
        child: SizedBox(
          width: 360,
          height: 450,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFD5EEFC),
                    Color(0xFFEDF7FC),
                    Color(0xFFFFF8EE),
                  ],
                  stops: [0.0, 0.58, 1.0],
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(
                    painter: _SkyPosterBackdropPainter(
                      seed: discovery.id.hashCode,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'HEUREKA',
                              style: TextStyle(
                                color: HeurekaTokens.ink,
                                fontSize: 11,
                                letterSpacing: 2.4,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.72),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: HeurekaTokens.warm.withValues(
                                        alpha: 0.35,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    eyebrow,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: HeurekaTokens.inkSoft,
                                      fontSize: 9.5,
                                      letterSpacing: 0.8,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        if (ingredientLabels.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.78),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: HeurekaTokens.accent.withValues(
                                  alpha: 0.30,
                                ),
                              ),
                            ),
                            child: Text(
                              ingredientLabels.join('  ✦  '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: HeurekaTokens.accentDeep,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        const SizedBox(height: 16),
                        Text(
                          discovery.title,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: HeurekaTokens.ink,
                            fontSize: 25,
                            height: 1.16,
                            letterSpacing: -0.6,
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
                            fontSize: 13.5,
                            height: 1.48,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const Spacer(),
                        if (discovery.possibleForms.isNotEmpty) ...[
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: discovery.possibleForms
                                .take(3)
                                .map(
                                  (form) => Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.72,
                                      ),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      form,
                                      style: const TextStyle(
                                        color: HeurekaTokens.inkSoft,
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(growable: false),
                          ),
                          const SizedBox(height: 14),
                        ],
                        Row(
                          children: [
                            Expanded(
                              child: _ScoreMeter(
                                label: strings.noveltyLabel.toUpperCase(),
                                value: discovery.noveltyScore,
                                color: HeurekaTokens.warm,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: _ScoreMeter(
                                label: strings.feasibilityLabel.toUpperCase(),
                                value: discovery.feasibilityScore,
                                color: HeurekaTokens.accentDeep,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Divider(height: 1, color: Color(0x331B2632)),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(
                              Icons.flare_rounded,
                              size: 13,
                              color: HeurekaTokens.warm,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                strings.posterFooterTagline,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: HeurekaTokens.inkFaint,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'heureka.sky',
                              style: TextStyle(
                                color: HeurekaTokens.inkFaint,
                                fontSize: 10.5,
                                letterSpacing: 0.4,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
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

class _ScoreMeter extends StatelessWidget {
  const _ScoreMeter({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: HeurekaTokens.inkFaint,
            fontSize: 9,
            letterSpacing: 1.3,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            height: 4,
            child: LinearProgressIndicator(
              value: clamped,
              backgroundColor: Colors.white.withValues(alpha: 0.65),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
      ],
    );
  }
}

class _SkyPosterBackdropPainter extends CustomPainter {
  const _SkyPosterBackdropPainter({required this.seed});

  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final orbitPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = HeurekaTokens.accent.withValues(alpha: 0.14);

    final focal = Offset(size.width * 0.84, size.height * 0.18);
    canvas.drawCircle(focal, size.width * 0.34, orbitPaint);
    canvas.drawCircle(focal, size.width * 0.56, orbitPaint);

    final glowPaint = Paint()
      ..shader = ui.Gradient.radial(focal, size.width * 0.42, [
        HeurekaTokens.warm.withValues(alpha: 0.16),
        HeurekaTokens.warm.withValues(alpha: 0.0),
      ]);
    canvas.drawCircle(focal, size.width * 0.42, glowPaint);

    final rng = math.Random(seed);
    final starPaint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < 14; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height * 0.55;
      final r = 1.1 + rng.nextDouble() * 1.4;
      starPaint.color = (i.isEven ? HeurekaTokens.warm : HeurekaTokens.accent)
          .withValues(alpha: 0.18 + rng.nextDouble() * 0.22);
      canvas.drawCircle(Offset(x, y), r, starPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SkyPosterBackdropPainter oldDelegate) =>
      oldDelegate.seed != seed;
}
