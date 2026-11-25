
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../../../../core/di/service_locator.dart';
import '../../../../agora/domain/repositories/agora_uid_repository.dart';
import '../../models/login/login_request_model.dart';
import '../../models/register/register_request_model.dart';
import '../../models/user/user_model.dart';

class AuthRemoteDataSource {
  final FirebaseAuth _firebaseAuth;

  AuthRemoteDataSource(this._firebaseAuth);

  Future<UserModel> register(RegisterRequestModel request) async {
    final credential =
    await _firebaseAuth.createUserWithEmailAndPassword(
      email: request.email.trim(),
      password: request.password,
    );

    final firebaseUser = credential.user;

    if (firebaseUser == null) {
      throw Exception('Failed to create Firebase user');
    }

    await firebaseUser.updateDisplayName(request.name.trim());

    await _printFirebaseIdTokenForTesting(firebaseUser);

    return UserModel(
      uid: firebaseUser.uid,
      name: request.name.trim(),
      email: firebaseUser.email ?? request.email.trim(),
      photoUrl: firebaseUser.photoURL,
      createdAt: DateTime.now(),
    );
  }

  Future<void> login(LoginRequestModel request) async {
    final credential =
    await _firebaseAuth.signInWithEmailAndPassword(
      email: request.email.trim(),
      password: request.password,
    );

    final firebaseUser = credential.user;

    if (firebaseUser == null) {
      throw Exception('Failed to login Firebase user');
    }

    await _printFirebaseIdTokenForTesting(firebaseUser);
    final agoraUid = await getIt<AgoraUidRepository>()
        .getOrCreateAgoraUid();

    debugPrint('Agora UID: $agoraUid');
  }

  Future<void> _printFirebaseIdTokenForTesting(
      User firebaseUser,
      ) async {
    final idToken = await firebaseUser.getIdToken(true);

    debugPrint('FIREBASE_ID_TOKEN_FOR_TESTING: $idToken');
  }

  Future<void> logout() async {
    await _firebaseAuth.signOut();
  }

  Stream<bool> get authStateChanges {
    return _firebaseAuth.authStateChanges().map(
          (user) => user != null,
    );
  }

  bool get isAuthenticated => _firebaseAuth.currentUser != null;

  String? get currentUserId => _firebaseAuth.currentUser?.uid;
}
