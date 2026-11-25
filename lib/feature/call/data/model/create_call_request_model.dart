import 'call_model.dart';

class CreateCallRequestModel {
  final String receiverId;
  final CallType callType;

  const CreateCallRequestModel({
    required this.receiverId,
    required this.callType,
  });
}