
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../data/model/call_model.dart';

part 'call_state.freezed.dart';

@freezed
abstract class CallState with _$CallState {
  const factory CallState({
    @Default([]) List<CallModel> incomingCalls,
    CallModel? currentCall,
    String? createdCallId,
    @Default(false) bool isLoading,
    String? errorMessage,
  }) = _CallState;

  factory CallState.initial() => const CallState();
}
