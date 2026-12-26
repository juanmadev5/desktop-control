import 'package:material_ui/material_ui.dart';

import '../../../domain/models/keyboard_key.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../core/app_theme.dart';
import '../../core/section_card.dart';
import 'key_button.dart';
import 'key_labels.dart';

enum _KeyGroup {
  common(4, [
    KeyboardKey.escape,
    KeyboardKey.tab,
    KeyboardKey.delete,
    KeyboardKey.backspace,
    KeyboardKey.home,
    KeyboardKey.arrowUp,
    KeyboardKey.end,
    KeyboardKey.enter,
    KeyboardKey.arrowLeft,
    KeyboardKey.arrowDown,
    KeyboardKey.arrowRight,
    KeyboardKey.space,
    KeyboardKey.pageUp,
    KeyboardKey.pageDown,
    KeyboardKey.insert,
    KeyboardKey.printScreen,
  ]),
  characters(6, [
    KeyboardKey.a,
    KeyboardKey.b,
    KeyboardKey.c,
    KeyboardKey.d,
    KeyboardKey.e,
    KeyboardKey.f,
    KeyboardKey.g,
    KeyboardKey.h,
    KeyboardKey.i,
    KeyboardKey.j,
    KeyboardKey.k,
    KeyboardKey.l,
    KeyboardKey.m,
    KeyboardKey.n,
    KeyboardKey.o,
    KeyboardKey.p,
    KeyboardKey.q,
    KeyboardKey.r,
    KeyboardKey.s,
    KeyboardKey.t,
    KeyboardKey.u,
    KeyboardKey.v,
    KeyboardKey.w,
    KeyboardKey.x,
    KeyboardKey.y,
    KeyboardKey.z,
    KeyboardKey.digit0,
    KeyboardKey.digit1,
    KeyboardKey.digit2,
    KeyboardKey.digit3,
    KeyboardKey.digit4,
    KeyboardKey.digit5,
    KeyboardKey.digit6,
    KeyboardKey.digit7,
    KeyboardKey.digit8,
    KeyboardKey.digit9,
  ]),
  function(4, [
    KeyboardKey.f1,
    KeyboardKey.f2,
    KeyboardKey.f3,
    KeyboardKey.f4,
    KeyboardKey.f5,
    KeyboardKey.f6,
    KeyboardKey.f7,
    KeyboardKey.f8,
    KeyboardKey.f9,
    KeyboardKey.f10,
    KeyboardKey.f11,
    KeyboardKey.f12,
  ]);

  const _KeyGroup(this.columnCount, this.keys);

  final int columnCount;
  final List<KeyboardKey> keys;
}

class KeysCard extends StatefulWidget {
  const KeysCard({
    required this.heldModifiers,
    required this.onModifierToggled,
    required this.onModifiersPressed,
    required this.onKeyPressed,
    super.key,
  });

  final Set<KeyModifier> heldModifiers;
  final ValueChanged<KeyModifier> onModifierToggled;
  final VoidCallback onModifiersPressed;
  final ValueChanged<KeyboardKey> onKeyPressed;

  @override
  State<KeysCard> createState() => _KeysCardState();
}

class _KeysCardState extends State<KeysCard> {
  _KeyGroup _selectedGroup = _KeyGroup.common;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return SectionCard(
      title: localizations.keys,
      children: [
        Row(
          spacing: AppSpacing.small,
          children: [
            for (final modifier in KeyModifier.values)
              Expanded(
                child: KeyButton(
                  label: localizations.modifierLabel(modifier),
                  isHeld: widget.heldModifiers.contains(modifier),
                  onPressed: () => widget.onModifierToggled(modifier),
                ),
              ),
          ],
        ),
        _HeldModifiersRow(
          heldModifiers: widget.heldModifiers,
          onPressed: widget.onModifiersPressed,
        ),
        SegmentedButton<_KeyGroup>(
          showSelectedIcon: false,
          segments: [
            for (final group in _KeyGroup.values)
              ButtonSegment(
                value: group,
                label: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(switch (group) {
                    _KeyGroup.common => localizations.commonKeys,
                    _KeyGroup.characters => localizations.characterKeys,
                    _KeyGroup.function => localizations.functionKeys,
                  }),
                ),
              ),
          ],
          selected: {_selectedGroup},
          onSelectionChanged: (selection) =>
              setState(() => _selectedGroup = selection.single),
        ),
        _KeyGrid(group: _selectedGroup, onKeyPressed: widget.onKeyPressed),
      ],
    );
  }
}

class _HeldModifiersRow extends StatelessWidget {
  const _HeldModifiersRow({
    required this.heldModifiers,
    required this.onPressed,
  });

  final Set<KeyModifier> heldModifiers;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final hasHeldModifiers = heldModifiers.isNotEmpty;
    final heldLabels = KeyModifier.values
        .where(heldModifiers.contains)
        .map(localizations.modifierLabel)
        .join(' + ');
    return Row(
      children: [
        Expanded(
          child: Text(
            hasHeldModifiers
                ? localizations.heldModifiers(heldLabels)
                : localizations.modifiersHint,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        TextButton(
          onPressed: hasHeldModifiers ? onPressed : null,
          child: Text(localizations.pressAlone),
        ),
      ],
    );
  }
}

class _KeyGrid extends StatelessWidget {
  const _KeyGrid({required this.group, required this.onKeyPressed});

  final _KeyGroup group;
  final ValueChanged<KeyboardKey> onKeyPressed;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Column(
      spacing: AppSpacing.small,
      children: [
        for (
          var start = 0;
          start < group.keys.length;
          start += group.columnCount
        )
          Row(
            spacing: AppSpacing.small,
            children: [
              for (final key in group.keys.skip(start).take(group.columnCount))
                Expanded(
                  child: KeyButton(
                    label: localizations.keyLabel(key),
                    icon: _iconFor(key),
                    onPressed: () => onKeyPressed(key),
                  ),
                ),
            ],
          ),
      ],
    );
  }

  IconData? _iconFor(KeyboardKey key) => switch (key) {
    KeyboardKey.arrowUp => Icons.arrow_upward,
    KeyboardKey.arrowDown => Icons.arrow_downward,
    KeyboardKey.arrowLeft => Icons.arrow_back,
    KeyboardKey.arrowRight => Icons.arrow_forward,
    KeyboardKey.backspace => Icons.backspace_outlined,
    _ => null,
  };
}
