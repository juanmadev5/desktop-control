import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../core/app_theme.dart';

/// A fixed strip that turns under the finger like the wheel of a mouse: it
/// advances in notches and has neither a position nor an end.
class ScrollWheel extends StatefulWidget {
  const ScrollWheel({required this.onScroll, super.key});

  /// Receives the notches turned, positive towards the bottom.
  final ValueChanged<int> onScroll;

  @override
  State<ScrollWheel> createState() => _ScrollWheelState();
}

class _ScrollWheelState extends State<ScrollWheel> {
  static const double _notchDistance = 22;

  final _rotation = ValueNotifier<double>(0);
  int? _activePointer;
  double _distanceSinceNotch = 0;

  @override
  void dispose() {
    _rotation.dispose();
    super.dispose();
  }

  void _handleDown(PointerDownEvent event) {
    if (_activePointer != null) return;
    _activePointer = event.pointer;
    _distanceSinceNotch = 0;
  }

  void _handleMove(PointerMoveEvent event) {
    if (event.pointer != _activePointer) return;
    _rotation.value += event.delta.dy;
    _distanceSinceNotch += event.delta.dy;
    final notches = (_distanceSinceNotch / _notchDistance).truncate();
    if (notches == 0) return;
    _distanceSinceNotch -= notches * _notchDistance;
    _turn(notches);
  }

  void _handleEnd(PointerEvent event) {
    if (event.pointer == _activePointer) _activePointer = null;
  }

  void _turn(int notches) {
    HapticFeedback.selectionClick();
    widget.onScroll(notches);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Semantics(
      label: AppLocalizations.of(context).scrollWheel,
      onIncrease: () => _turn(-1),
      onDecrease: () => _turn(1),
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: _handleDown,
        onPointerMove: _handleMove,
        onPointerUp: _handleEnd,
        onPointerCancel: _handleEnd,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppSizes.cornerRadius),
          child: ColoredBox(
            color: colorScheme.surfaceContainerHighest,
            child: CustomPaint(
              size: Size.infinite,
              painter: _WheelPainter(
                rotation: _rotation,
                ridgeColor: colorScheme.onSurfaceVariant,
                ridgeDistance: _notchDistance,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Draws ridges on a cylinder seen from the front: they get closer and fainter
/// towards the edges, where the surface curves away.
class _WheelPainter extends CustomPainter {
  _WheelPainter({
    required this.rotation,
    required this.ridgeColor,
    required this.ridgeDistance,
  }) : super(repaint: rotation);

  static const double _ridgeThickness = 3;
  static const double _ridgeWidthFactor = 0.6;

  final ValueNotifier<double> rotation;
  final Color ridgeColor;
  final double ridgeDistance;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.height / 2;
    if (radius <= 0) return;
    final halfTurn = radius * pi / 2;
    final ridgeWidth = size.width * _ridgeWidthFactor;
    final firstRidge = (-halfTurn / ridgeDistance).ceil() * ridgeDistance;
    final phase = rotation.value % ridgeDistance;
    for (
      var arcPosition = firstRidge - ridgeDistance + phase;
      arcPosition < halfTurn;
      arcPosition += ridgeDistance
    ) {
      final angle = arcPosition / radius;
      final facing = cos(angle);
      if (angle.abs() >= pi / 2) continue;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(size.width / 2, radius + radius * sin(angle)),
            width: ridgeWidth,
            height: _ridgeThickness * facing,
          ),
          const Radius.circular(_ridgeThickness),
        ),
        Paint()..color = ridgeColor.withValues(alpha: facing),
      );
    }
  }

  @override
  bool shouldRepaint(_WheelPainter oldDelegate) =>
      oldDelegate.ridgeColor != ridgeColor ||
      oldDelegate.ridgeDistance != ridgeDistance;
}
