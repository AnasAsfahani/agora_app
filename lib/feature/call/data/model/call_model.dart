
import 'package:cloud_firestore/cloud_firestore.dart';

enum CallType {
  voice,
  video,
}

enum CallStatus {
  ringing,
  accepted,
  rejected,
  ended,
  missed,
  busy,
}

class CallModel {
  final String callId;
  final String callerId;
  final String receiverId;
  final CallType callType;
  final CallStatus status;
  final DateTime? createdAt;

  const CallModel({
    required this.callId,
    required this.callerId,
    required this.receiverId,
    required this.callType,
    required this.status,
    this.createdAt,
  });

  factory CallModel.fromDocument(
      DocumentSnapshot<Map<String, dynamic>> document,
      ) {
    final data = document.data();

    if (data == null) {
      throw const FormatException(
        'Call document does not exist.',
      );
    }

    return CallModel(
      callId: document.id,
      callerId: data['callerId'] as String,
      receiverId: data['receiverId'] as String,
      callType: CallType.values.byName(
        data['callType'] as String,
      ),
      status: CallStatus.values.byName(
        data['status'] as String,
      ),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
