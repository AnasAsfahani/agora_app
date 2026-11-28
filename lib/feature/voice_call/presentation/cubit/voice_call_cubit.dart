import 'package:agora_app/core/network/api_result.dart';
import 'package:agora_app/feature/voice_call/domain/repositories/voice_call_repo.dart';
import 'package:agora_app/feature/voice_call/presentation/cubit/voice_call_state.dart';

import '../../../../core/cubits/base_cubit/base_cubit.dart';

class VoiceCallCubit extends BaseCubit<VoiceCallState> {
  final VoiceCallRepo repo;

  VoiceCallCubit(this.repo) : super(const VoiceCallState.initial());

  bool _isStartingCall = false;
  bool _isEndingCall = false;

  Future<void> emitStartVoiceCalling(String channelName) async {
    if (_isStartingCall || _isEndingCall) return;

    _isStartingCall = true;
    safeEmit(const VoiceCallState.loading());

    try {
      final response = await repo.startVoiceCalling(
        channelName: channelName,
      );

      response.when(
        success: (_) => safeEmit(const VoiceCallState.success()),
        failure: (errorModel) => safeEmit(
          VoiceCallState.error(error: errorModel.message),
        ),
      );
    } catch (e) {
      safeEmit(VoiceCallState.error(error: e.toString()));
    } finally {
      _isStartingCall = false;
    }
  }

  Future<void> emitEndVoiceCalling() async {
    if (_isEndingCall) return;

    _isEndingCall = true;
    safeEmit(const VoiceCallState.ending());

    try {
      final response = await repo.endVoiceCalling();

      response.when(
        success: (_) => safeEmit(const VoiceCallState.ended()),
        failure: (errorModel) => safeEmit(
          VoiceCallState.error(error: errorModel.message),
        ),
      );
    } catch (e) {
      safeEmit(VoiceCallState.error(error: e.toString()));
    } finally {
      _isEndingCall = false;
    }
  }
}