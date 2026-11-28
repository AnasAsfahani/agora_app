import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../call/data/model/call_model.dart';
import '../../../call/presentation/cubit/call_cubit.dart';
import '../../../call/presentation/cubit/call_state.dart';
import '../cubit/voice_call_cubit.dart';
import '../cubit/voice_call_state.dart';
import 'call_participant_avatar.dart';
import 'call_connection_status.dart';
import 'call_audio_visualizer.dart';
import 'call_controls_panel.dart';

class VoiceCallScreenBody extends StatelessWidget {
  const VoiceCallScreenBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<CallCubit, CallState>(
      listenWhen: (previous, current) {
        final status = current.currentCall?.status;

        const terminalStatuses = {
          CallStatus.ended,
          CallStatus.rejected,
          CallStatus.missed,
          CallStatus.busy,
        };

        return previous.currentCall?.status != status &&
            terminalStatuses.contains(status);
      },
      listener: (context, callState) {
        _handleCallFinished(context);
      },
      child: BlocBuilder<VoiceCallCubit, VoiceCallState>(
        builder: (context, voiceCallState) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 16),

                _buildHeader(),

                const Spacer(flex: 2),

                const CallParticipantAvatar(),

                const SizedBox(height: 32),

                const Text(
                  'Voice Call',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),

                const SizedBox(height: 12),

                BlocBuilder<CallCubit, CallState>(
                  builder: (context, callState) {
                    final call = callState.currentCall;

                    String status;

                    if (call == null) {
                      status = 'Loading call...';
                    } else {
                      switch (call.status) {
                        case CallStatus.ringing:
                          status = 'Calling...';
                          break;

                        case CallStatus.accepted:
                          status = _getStatus(voiceCallState);
                          break;

                        case CallStatus.rejected:
                          status = 'Call rejected';
                          break;

                        case CallStatus.ended:
                          status = _getStatus(voiceCallState);
                          break;

                        case CallStatus.missed:
                          status = 'Missed call';
                          break;

                        case CallStatus.busy:
                          status = 'User is busy';
                          break;
                      }
                    }

                    return CallConnectionStatus(status: status);
                  },
                ),

                const SizedBox(height: 30),

                const CallAudioVisualizer(),

                const Spacer(flex: 2),

                const CallControlsPanel(),

                const SizedBox(height: 32),

                const Text(
                  'End the call whenever you are ready',
                  style: TextStyle(
                    color: Color(0xFF777E90),
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _handleCallFinished(BuildContext context) async {
    final voiceCallCubit = context.read<VoiceCallCubit>();

    await voiceCallCubit.emitEndVoiceCalling();

    if (!context.mounted) return;

    final cleanupSucceeded = voiceCallCubit.state.maybeWhen(
      ended: () => true,
      orElse: () => false,
    );

    if (cleanupSucceeded) {
      Navigator.of(context).maybePop();
    }
  }
  Widget _buildHeader() {
    return const SizedBox(
      height: 42,
      child: Center(
        child: Text(
          'VOICE SESSION',
          style: TextStyle(
            color: Color(0xFF8F97AA),
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
          ),
        ),
      ),
    );
  }

  String _getStatus(VoiceCallState state) {
    return state.when(
      initial: () => 'Initializing...',
      loading: () => 'Connecting...',
      success: () => 'Connected',
      ending: () => 'Ending call...',
      ended: () => 'Call ended',
      error: (error) => error,
    );
  }
}