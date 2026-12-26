import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/pointer_button.dart';
import '../../core/app_theme.dart';
import '../../core/failure_snack_bar.dart';
import '../view_models/remote_pointer_cubit.dart';
import '../view_models/remote_pointer_state.dart';
import 'pointer_buttons.dart';
import 'scroll_wheel.dart';
import 'touchpad.dart';

class PointerView extends StatelessWidget {
  const PointerView({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RemotePointerCubit>();
    return BlocListener<RemotePointerCubit, RemotePointerState>(
      listener: _showFailure,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.medium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.small,
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.small,
                  children: [
                    Expanded(
                      child: Touchpad(
                        onMove: cubit.move,
                        onTap: () => cubit.click(PointerButton.left),
                      ),
                    ),
                    SizedBox(
                      width: AppSizes.scrollWheelWidth,
                      child: ScrollWheel(onScroll: cubit.scroll),
                    ),
                  ],
                ),
              ),
              PointerButtons(onClick: cubit.click),
            ],
          ),
        ),
      ),
    );
  }

  void _showFailure(BuildContext context, RemotePointerState state) {
    if (state case RemotePointerFailed(:final code)) {
      showFailureSnackBar(context, code);
    }
  }
}
