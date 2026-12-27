import 'package:material_ui/material_ui.dart';

import '../../../domain/models/pointer_button.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../core/app_theme.dart';

class PointerButtons extends StatelessWidget {
  const PointerButtons({required this.onClick, super.key});

  static const int _sideButtonFlex = 2;
  static const int _middleButtonFlex = 1;

  final ValueChanged<PointerButton> onClick;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: AppSizes.pointerButtonHeight,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.small,
      children: [
        for (final button in PointerButton.values)
          Expanded(
            flex: button == PointerButton.middle
                ? _middleButtonFlex
                : _sideButtonFlex,
            child: _PointerButton(
              button: button,
              onPressed: () => onClick(button),
            ),
          ),
      ],
    ),
  );
}

class _PointerButton extends StatelessWidget {
  const _PointerButton({required this.button, required this.onPressed});

  final PointerButton button;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final label = switch (button) {
      PointerButton.left => localizations.leftClick,
      PointerButton.middle => localizations.middleClick,
      PointerButton.right => localizations.rightClick,
    };
    return Tooltip(
      message: label,
      child: FilledButton.tonal(
        style: FilledButton.styleFrom(
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.cornerRadius),
          ),
        ),
        onPressed: onPressed,
        child: switch (button) {
          PointerButton.middle => Icon(Icons.mouse, semanticLabel: label),
          PointerButton.left ||
          PointerButton.right => Text(label, textAlign: TextAlign.center),
        },
      ),
    );
  }
}
