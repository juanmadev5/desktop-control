import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../core/app_theme.dart';

/// Reads raw touches because gesture recognizers swallow the first pixels of a
/// drag, which would make small movements impossible.
class Touchpad extends StatefulWidget {
  const Touchpad({required this.onMove, required this.onTap, super.key});

  final void Function(Offset delta, Duration elapsed) onMove;
  final VoidCallback onTap;

  @override
  State<Touchpad> createState() => _TouchpadState();
}

class _TouchpadState extends State<Touchpad> {
  static const Duration _maxTapDuration = Duration(milliseconds: 250);
  static const double _maxTapDistance = 8;

  int? _activePointer;
  Duration _downTime = Duration.zero;
  Duration _lastMoveTime = Duration.zero;
  double _travelledDistance = 0;

  void _handleDown(PointerDownEvent event) {
    if (_activePointer != null) return;
    _activePointer = event.pointer;
    _downTime = event.timeStamp;
    _lastMoveTime = event.timeStamp;
    _travelledDistance = 0;
  }

  void _handleMove(PointerMoveEvent event) {
    if (event.pointer != _activePointer) return;
    _travelledDistance += event.delta.distance;
    widget.onMove(event.delta, event.timeStamp - _lastMoveTime);
    _lastMoveTime = event.timeStamp;
  }

  void _handleUp(PointerUpEvent event) {
    if (event.pointer != _activePointer) return;
    _activePointer = null;
    final isTap =
        _travelledDistance <= _maxTapDistance &&
        event.timeStamp - _downTime <= _maxTapDuration;
    if (isTap) widget.onTap();
  }

  void _handleCancel(PointerCancelEvent event) {
    if (event.pointer == _activePointer) _activePointer = null;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _handleDown,
      onPointerMove: _handleMove,
      onPointerUp: _handleUp,
      onPointerCancel: _handleCancel,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppSizes.cornerRadius),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.medium),
            child: Text(
              AppLocalizations.of(context).touchpadHint,
              textAlign: TextAlign.center,
              style: TextStyle(color: colorScheme.onSurfaceVariant),
            ),
          ),
        ),
      ),
    );
  }
}
