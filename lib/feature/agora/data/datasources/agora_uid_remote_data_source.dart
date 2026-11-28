
import 'package:agora_app/core/network/api_constants.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AgoraUidRemoteDataSource {
  final Dio _dio;
  final FirebaseAuth _firebaseAuth;


  AgoraUidRemoteDataSource(
      this._dio,
      this._firebaseAuth,
      );

  Future<int> getOrCreateAgoraUid() async {
    final firebaseUser = _firebaseAuth.currentUser;

    if (firebaseUser == null) {
      throw StateError('User is not authenticated.');
    }

    final idToken = await firebaseUser.getIdToken();

    if (idToken == null || idToken.isEmpty) {
      throw StateError('Failed to get Firebase ID Token.');
    }

    final response = await _dio.post(
      ApiConstants.getOrCreateAgoraUid,
      options: Options(
        headers: {
          'Authorization': 'Bearer $idToken',
          'Content-Type': 'application/json',
        },
      ),
    );

    final responseData = response.data;

    if (responseData is! Map) {
      throw const FormatException(
        'Invalid Agora UID response.',
      );
    }

    final data = Map<String, dynamic>.from(responseData);

    final agoraUid = data['agoraUid'];

    if (data['success'] != true ||
        agoraUid is! num ||
        agoraUid <= 0 ||
        agoraUid != agoraUid.toInt()) {
      throw const FormatException(
        'Invalid Agora UID response.',
      );
    }

    return agoraUid.toInt();
  }
}
