import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../call/presentation/cubit/call_cubit.dart';
import '../../../call/presentation/cubit/call_state.dart';
import 'call_control_button.dart';

class CallControlsPanel extends StatelessWidget {
  const CallControlsPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CallCubit, CallState>(
      builder: (context, state) {
        final call = state.currentCall;

        final canEndCall = call != null &&
            !state.isLoading;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 24,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFF191E2C),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: Colors.white.withOpacity(0.05),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              const CallControlButton(
                icon: Icons.mic_off_rounded,
                label: 'Mute',
                onPressed: null,
              ),

              const CallControlButton(
                icon: Icons.volume_up_rounded,
                label: 'Speaker',
                onPressed: null,
              ),

              CallControlButton(
                icon: Icons.call_end_rounded,
                label: state.isLoading ? 'Ending...' : 'End call',
                isDestructive: true,
                onPressed: canEndCall
                    ? () {
                  context.read<CallCubit>().endCall(
                    call.callId,
                  );
                }
                    : null,
              ),
            ],
          ),
        );
      },
    );
  }
}