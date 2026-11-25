
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../model/call_model.dart';
import '../../model/create_call_request_model.dart';
import '../../model/update_call_status_request_model.dart';


class CallRemoteDataSource {
  final FirebaseFirestore _fireStore;
  final FirebaseAuth _firebaseAuth;

  CallRemoteDataSource(
      this._fireStore,
      this._firebaseAuth,
      );

  CollectionReference<Map<String, dynamic>> get _callsCollection =>
      _fireStore.collection('calls');

  String get _currentUserId {
    final user = _firebaseAuth.currentUser;

    if (user == null) {
      throw StateError('User is not authenticated.');
    }

    return user.uid;
  }

  Future<String> createCall(
      CreateCallRequestModel request,
      ) async {
    final currentUserId = _currentUserId;

    if (request.receiverId == currentUserId) {
      throw ArgumentError('You cannot call yourself.');
    }

    final callReference = _callsCollection.doc();

    await callReference.set({
      'callerId': currentUserId,
      'receiverId': request.receiverId,
      'callType': request.callType.name,
      'status': CallStatus.ringing.name,
      'createdAt': FieldValue.serverTimestamp(),
    });

    return callReference.id;
  }

  Stream<List<CallModel>> listenToIncomingCalls() {
    final currentUserId = _currentUserId;

    return _callsCollection
        .where('receiverId', isEqualTo: currentUserId)
        .where(
      'status',
      isEqualTo: CallStatus.ringing.name,
    )
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
          .map(CallModel.fromDocument)
          .toList(),
    );
  }

  Stream<CallModel?> listenToCall(String callId) {
    return _callsCollection
        .doc(callId)
        .snapshots()
        .map((document) {
      if (!document.exists) return null;

      return CallModel.fromDocument(document);
    });
  }

  Future<void> acceptCall(String callId) async {
    await _updateCallStatus(
      UpdateCallStatusRequestModel(
        callId: callId,
        status: CallStatus.accepted,
      ),
      allowedCurrentStatus: CallStatus.ringing,
      receiverOnly: true,
    );
  }

  Future<void> rejectCall(String callId) async {
    await _updateCallStatus(
      UpdateCallStatusRequestModel(
        callId: callId,
        status: CallStatus.rejected,
      ),
      allowedCurrentStatus: CallStatus.ringing,
      receiverOnly: true,
    );
  }

  Future<void> endCall(String callId) async {
    final currentUserId = _currentUserId;
    final reference = _callsCollection.doc(callId);

    await _fireStore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);

      if (!snapshot.exists || snapshot.data() == null) {
        throw StateError('Call does not exist.');
      }

      final data = snapshot.data()!;

      final callerId = data['callerId'] as String;
      final receiverId = data['receiverId'] as String;
      final currentStatus = data['status'] as String;

      if (currentUserId != callerId &&
          currentUserId != receiverId) {
        throw StateError('You are not a participant in this call.');
      }

      if (currentStatus != CallStatus.accepted.name &&
          currentStatus != CallStatus.ringing.name) {
        throw StateError('This call cannot be ended.');
      }

      transaction.update(reference, {
        'status': CallStatus.ended.name,
        'endedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> _updateCallStatus(
      UpdateCallStatusRequestModel request, {
        required CallStatus allowedCurrentStatus,
        required bool receiverOnly,
      }) async {
    final currentUserId = _currentUserId;
    final reference = _callsCollection.doc(request.callId);

    await _fireStore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);

      if (!snapshot.exists || snapshot.data() == null) {
        throw StateError('Call does not exist.');
      }

      final data = snapshot.data()!;

      final receiverId = data['receiverId'] as String;
      final currentStatus = data['status'] as String;

      if (receiverOnly && currentUserId != receiverId) {
        throw StateError('Only the receiver can perform this action.');
      }

      if (currentStatus != allowedCurrentStatus.name) {
        throw StateError('Call status has already changed.');
      }

      transaction.update(reference, {
        'status': request.status.name,
        if (request.status == CallStatus.accepted)
          'acceptedAt': FieldValue.serverTimestamp(),
        if (request.status == CallStatus.rejected)
          'rejectedAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
