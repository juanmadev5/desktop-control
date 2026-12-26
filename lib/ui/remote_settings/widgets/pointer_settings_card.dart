import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/pointer_preferences.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../core/failure_snack_bar.dart';
import '../../core/section_card.dart';
import '../view_models/pointer_settings_cubit.dart';
import '../view_models/pointer_settings_state.dart';

class PointerSettingsCard extends StatelessWidget {
  const PointerSettingsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final cubit = context.read<PointerSettingsCubit>();
    return BlocConsumer<PointerSettingsCubit, PointerSettingsState>(
      listener: _showFailure,
      builder: (context, state) => SectionCard(
        title: localizations.mouse,
        children: [
          _PercentageSlider(
            label: localizations.pointerSensitivity,
            description: localizations.pointerSensitivityDescription,
            percentage: state.preferences.sensitivity,
            minPercentage: PointerPreferences.minSensitivity,
            onChanged: cubit.setSensitivity,
            onChangeEnd: cubit.save,
          ),
          _PercentageSlider(
            label: localizations.pointerAcceleration,
            description: localizations.pointerAccelerationDescription,
            percentage: state.preferences.acceleration,
            minPercentage: PointerPreferences.minAcceleration,
            onChanged: cubit.setAcceleration,
            onChangeEnd: cubit.save,
          ),
        ],
      ),
    );
  }

  void _showFailure(BuildContext context, PointerSettingsState state) {
    if (state.failure case final failure?) {
      showFailureSnackBar(context, failure);
    }
  }
}

class _PercentageSlider extends StatelessWidget {
  const _PercentageSlider({
    required this.label,
    required this.description,
    required this.percentage,
    required this.minPercentage,
    required this.onChanged,
    required this.onChangeEnd,
  });

  static const int _step = 10;

  final String label;
  final String description;
  final int percentage;
  final int minPercentage;
  final ValueChanged<int> onChanged;
  final VoidCallback onChangeEnd;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: textTheme.titleSmall)),
            Text(localizations.percentage(percentage)),
          ],
        ),
        Text(description, style: textTheme.bodySmall),
        Slider(
          min: minPercentage.toDouble(),
          max: PointerPreferences.maxPercentage.toDouble(),
          divisions:
              (PointerPreferences.maxPercentage - minPercentage) ~/ _step,
          value: percentage.toDouble(),
          semanticFormatterCallback: (position) =>
              '$label ${localizations.percentage(position.round())}',
          onChanged: (position) => onChanged(position.round()),
          onChangeEnd: (_) => onChangeEnd(),
        ),
      ],
    );
  }
}
