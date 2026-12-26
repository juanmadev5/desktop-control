import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/failure_snack_bar.dart';
import '../../core/page_body.dart';
import '../view_models/remote_keyboard_cubit.dart';
import '../view_models/remote_keyboard_state.dart';
import 'keys_card.dart';
import 'text_input_card.dart';

class KeyboardView extends StatelessWidget {
  const KeyboardView({
    required this.isSendingText,
    required this.onSendText,
    super.key,
  });

  final bool isSendingText;

  /// Completes with whether the text reached the computer.
  final Future<bool> Function(String text) onSendText;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RemoteKeyboardCubit>();
    return BlocConsumer<RemoteKeyboardCubit, RemoteKeyboardState>(
      listener: (context, state) {
        if (state.failure case final failure?) {
          showFailureSnackBar(context, failure);
        }
      },
      builder: (context, state) => PageBody(
        children: [
          TextInputCard(isSending: isSendingText, onSend: onSendText),
          KeysCard(
            heldModifiers: state.heldModifiers,
            onModifierToggled: cubit.toggleModifier,
            onModifiersPressed: cubit.pressHeldModifiers,
            onKeyPressed: cubit.press,
          ),
        ],
      ),
    );
  }
}
