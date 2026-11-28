import 'package:freezed_annotation/freezed_annotation.dart';

part 'voice_call_state.freezed.dart';

@freezed
class VoiceCallState with _$VoiceCallState {
  const factory VoiceCallState.initial() = _Initial;

  const factory VoiceCallState.loading() = Loading;

  const factory VoiceCallState.success() = Success;

  const factory VoiceCallState.ending() = Ending;

  const factory VoiceCallState.ended() = Ended;

  const factory VoiceCallState.error({
    required String error,
  }) = Error;
}