import 'package:flutter/material.dart';

/// Native iOS-style full-body swipe-down dismiss wrapper for modal sheets.
///
/// Allows users to pull downward from **anywhere** inside the sheet (header,
/// title, body, cards, or whitespace) whenever [scrollController] is at the top
/// (`offset <= 0.5`), while preserving normal upward/downward scrolling when
/// scrolled deeper into the sheet and never interfering with taps or chips.
class SkyDismissibleSheet extends StatefulWidget {
  const SkyDismissibleSheet({
    super.key,
    required this.scrollController,
    required this.onDismiss,
    required this.child,
    this.dismissDistance = 104.0,
    this.dismissVelocity = 520.0,
    this.headerDragHeight = 64.0,
  });

  final ScrollController scrollController;
  final VoidCallback onDismiss;
  final Widget child;
  final double dismissDistance;
  final double dismissVelocity;
  final double headerDragHeight;

  @override
  State<SkyDismissibleSheet> createState() => _SkyDismissibleSheetState();
}

class _SkyDismissibleSheetState extends State<SkyDismissibleSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _snapBackController;
  Animation<double>? _snapBackAnimation;

  int? _activePointer;
  Offset _downPosition = Offset.zero;
  double _lastMoveY = 0;
  Duration _lastMoveTime = Duration.zero;
  double _velocityY = 0;
  bool _startedAtTop = false;
  bool _startedInHeader = false;
  bool _draggingSheet = false;
  bool _dismissed = false;
  double _dragOffset = 0;

  @override
  void initState() {
    super.initState();
    _snapBackController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 210),
    )..addListener(_onSnapBackTick);
  }

  @override
  void dispose() {
    _snapBackController
      ..removeListener(_onSnapBackTick)
      ..dispose();
    super.dispose();
  }

  void _onSnapBackTick() {
    final anim = _snapBackAnimation;
    if (anim == null || !mounted) return;
    setState(() {
      _dragOffset = anim.value;
    });
  }

  bool get _isScrollAtTop {
    if (!widget.scrollController.hasClients) return true;
    return widget.scrollController.offset <= 0.5;
  }

  void _handlePointerDown(PointerDownEvent event) {
    if (_dismissed || _activePointer != null) return;
    _snapBackController.stop();
    _activePointer = event.pointer;
    _downPosition = event.position;
    _lastMoveY = event.position.dy;
    _lastMoveTime = event.timeStamp;
    _velocityY = 0;
    _startedAtTop = _isScrollAtTop;
    _startedInHeader = event.localPosition.dy <= widget.headerDragHeight;
    _draggingSheet = false;
  }

  void _handlePointerMove(PointerMoveEvent event) {
    if (_dismissed || event.pointer != _activePointer) return;

    final totalDx = event.position.dx - _downPosition.dx;
    final totalDy = event.position.dy - _downPosition.dy;

    if (!_draggingSheet) {
      final canDragFromBody = _startedAtTop && _isScrollAtTop;
      if (!_startedInHeader && !canDragFromBody) return;
      // Require clear downward vertical intent before engaging sheet drag so
      // button/chip taps and horizontal gestures are never interrupted.
      if (totalDy > 10.0 && totalDy > totalDx.abs() * 1.2) {
        _draggingSheet = true;
      } else {
        return;
      }
    }

    final dtMicros = (event.timeStamp - _lastMoveTime).inMicroseconds;
    if (dtMicros > 0) {
      final dy = event.position.dy - _lastMoveY;
      _velocityY = (dy / dtMicros) * 1000000.0;
    }
    _lastMoveY = event.position.dy;
    _lastMoveTime = event.timeStamp;

    final nextOffset = (_dragOffset + event.delta.dy).clamp(0.0, 640.0);
    if (nextOffset != _dragOffset) {
      setState(() {
        _dragOffset = nextOffset;
      });
    }
  }

  void _handlePointerEnd(PointerEvent event) {
    if (event.pointer != _activePointer) return;
    final wasDragging = _draggingSheet;
    final offset = _dragOffset;
    final velocity = _velocityY;
    _activePointer = null;
    _draggingSheet = false;

    if (!wasDragging || _dismissed) return;

    final shouldDismiss =
        event is PointerUpEvent &&
        (offset >= widget.dismissDistance ||
            (offset >= 36.0 && velocity >= widget.dismissVelocity));

    if (shouldDismiss) {
      _dismissed = true;
      widget.onDismiss();
      return;
    }

    if (offset > 0) {
      _snapBackAnimation = Tween<double>(begin: offset, end: 0).animate(
        CurvedAnimation(
          parent: _snapBackController,
          curve: Curves.easeOutCubic,
        ),
      );
      _snapBackController.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _handlePointerDown,
      onPointerMove: _handlePointerMove,
      onPointerUp: _handlePointerEnd,
      onPointerCancel: _handlePointerEnd,
      child: Transform.translate(
        offset: Offset(0, _dragOffset),
        child: widget.child,
      ),
    );
  }
}
