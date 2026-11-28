
import 'package:agora_app/core/network/api_constants.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AgoraTokenRemoteDataSource {
  final Dio _dio;
  final FirebaseAuth _firebaseAuth;



  AgoraTokenRemoteDataSource(
      this._dio,
      this._firebaseAuth,
      );

  Future<String> generateToken(String channelName) async {
    final firebaseUser = _firebaseAuth.currentUser;

    if (firebaseUser == null) {
      throw StateError('User is not authenticated.');
    }

    final idToken = await firebaseUser.getIdToken();

    if (idToken == null || idToken.isEmpty) {
      throw StateError('Failed to get Firebase ID Token.');
    }

    final response = await _dio.post(
      ApiConstants.agoraToken,
      data: {
        'channelName': channelName,
      },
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
        'Invalid Agora Token response.',
      );
    }

    final data = Map<String, dynamic>.from(responseData);

    final token = data['token'];
    final agoraUid = data['agoraUid'];
    final responseChannelName = data['channelName'];

    if (data['success'] != true ||
        token is! String ||
        token.isEmpty ||
        agoraUid is! num ||
        agoraUid <= 0 ||
        agoraUid != agoraUid.toInt() ||
        responseChannelName != channelName) {
      throw const FormatException(
        'Invalid Agora Token response.',
      );
    }

    return token;
  }
}
