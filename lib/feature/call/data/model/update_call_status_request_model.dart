
import 'call_model.dart';

class UpdateCallStatusRequestModel {
  final String callId;
  final CallStatus status;

  const UpdateCallStatusRequestModel({
    required this.callId,
    required this.status,
  });
}
