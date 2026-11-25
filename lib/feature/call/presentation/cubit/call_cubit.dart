
import 'dart:async';

import 'package:agora_app/core/network/api_result.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/model/call_model.dart';
import '../../data/model/create_call_request_model.dart';
import '../../domain/repo/call_repository.dart';
import 'call_state.dart';

class CallCubit extends Cubit<CallState> {
  final CallRepository _repository;

  StreamSubscription<List<CallModel>>? _incomingCallsSubscription;
  StreamSubscription<CallModel?>? _currentCallSubscription;

  CallCubit(this._repository) : super(CallState.initial());

  // ---------------------------------------------------------------------------
  // Create outgoing call
  // ---------------------------------------------------------------------------

  Future<String?> createCall(
      CreateCallRequestModel request,
      ) async {
    emit(state.copyWith(
      isLoading: true,
      errorMessage: null,
    ));

    try {
      final result = await _repository.createCall(request);

      return result.when(
        success: (callId) {
          if (callId == null || callId.isEmpty) {
            emit(state.copyWith(
              isLoading: false,
              errorMessage: 'Invalid call ID.',
            ));
            return null;
          }

          emit(state.copyWith(
            isLoading: false,
            createdCallId: callId,
          ));

          // The caller waits for the receiver to accept.
          listenToCall(callId);

          return callId;
        },
        failure: (errorModel) {
          emit(state.copyWith(
            isLoading: false,
            errorMessage: errorModel.message,
          ));

          return null;
        },
      );
    } catch (error) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: error.toString(),
      ));

      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // Incoming calls
  // ---------------------------------------------------------------------------

  void listenToIncomingCalls() {
    _incomingCallsSubscription?.cancel();

    _incomingCallsSubscription =
        _repository.listenToIncomingCalls().listen(
              (calls) {
            if (isClosed) return;

            emit(state.copyWith(
              incomingCalls: calls,
              errorMessage: null,
            ));
          },
          onError: (error) {
            if (isClosed) return;

            emit(state.copyWith(
              errorMessage: error.toString(),
            ));
          },
        );
  }

  // ---------------------------------------------------------------------------
  // Listen to a specific call
  // ---------------------------------------------------------------------------

  void listenToCall(String callId) {
    _currentCallSubscription?.cancel();

    _currentCallSubscription =
        _repository.listenToCall(callId).listen(
              (call) {
            if (isClosed) return;

            emit(state.copyWith(
              currentCall: call,
              errorMessage: null,
            ));
          },
          onError: (error) {
            if (isClosed) return;

            emit(state.copyWith(
              errorMessage: error.toString(),
            ));
          },
        );
  }

  // ---------------------------------------------------------------------------
  // Accept call
  // ---------------------------------------------------------------------------

  Future<void> acceptCall(String callId) async {
    final succeeded = await _performCallAction(
          () => _repository.acceptCall(callId),
    );

    if (succeeded) {
      listenToCall(callId);
    }
  }

  // ---------------------------------------------------------------------------
  // Reject call
  // ---------------------------------------------------------------------------

  Future<void> rejectCall(String callId) async {
    await _performCallAction(
          () => _repository.rejectCall(callId),
    );
  }

  // ---------------------------------------------------------------------------
  // End call
  // ---------------------------------------------------------------------------

  Future<void> endCall(String callId) async {
    final succeeded = await _performCallAction(
          () => _repository.endCall(callId),
    );

    if (!succeeded) return;

    await _currentCallSubscription?.cancel();
    _currentCallSubscription = null;

    emit(state.copyWith(
      currentCall: null,
      createdCallId: null,
    ));
  }

  // ---------------------------------------------------------------------------
  // Shared call action handler
  // ---------------------------------------------------------------------------

  Future<bool> _performCallAction(
      Future<ApiResult<void>> Function() action,
      ) async {
    emit(state.copyWith(
      isLoading: true,
      errorMessage: null,
    ));

    try {
      final result = await action();

      return result.when(
        success: (_) {
          emit(state.copyWith(isLoading: false));
          return true;
        },
        failure: (errorModel) {
          emit(state.copyWith(
            isLoading: false,
            errorMessage: errorModel.message,
          ));
          return false;
        },
      );
    } catch (error) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: error.toString(),
      ));

      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Dispose
  // ---------------------------------------------------------------------------

  @override
  Future<void> close() async {
    await _incomingCallsSubscription?.cancel();
    await _currentCallSubscription?.cancel();

    return super.close();
  }
}
