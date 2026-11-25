import '../../../../core/network/api_result.dart';
import '../../data/model/call_model.dart';
import '../../data/model/create_call_request_model.dart';

abstract class CallRepository {
  Future<ApiResult<String>> createCall(
      CreateCallRequestModel request,
      );

  Stream<List<CallModel>> listenToIncomingCalls();

  Stream<CallModel?> listenToCall(String callId);

  Future<ApiResult<void>> acceptCall(String callId);

  Future<ApiResult<void>> rejectCall(String callId);

  Future<ApiResult<void>> endCall(String callId);
}