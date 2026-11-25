
import 'package:agora_app/feature/call/data/model/call_model.dart';
import 'package:agora_app/feature/call/presentation/cubit/call_cubit.dart';
import 'package:agora_app/feature/voice_call/presentation/cubit/voice_call_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../call/presentation/cubit/call_state.dart';
import '../widgets/voice_call_screen_body.dart';

class VoiceCallScreen extends StatelessWidget {
  const VoiceCallScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<CallCubit, CallState>(
      listenWhen: (previous, current) {
        return previous.currentCall?.status != CallStatus.accepted &&
            current.currentCall?.status == CallStatus.accepted;
      },
      listener: (context, state) {
        final call = state.currentCall;
        if (call == null) return;

        context
            .read<VoiceCallCubit>()
            .emitStartVoiceCalling(call.callId);
      },
      child: const Scaffold(
        backgroundColor: Color(0xFF10131C),
        body: SafeArea(
          child: VoiceCallScreenBody(),
        ),
      ),
    );
  }
}
