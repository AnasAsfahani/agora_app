
import 'package:agora_app/feature/auth/domain/repositories/auth_repo.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/errors/auth_exception.dart';
import '../../domain/repositories/user_repo.dart';
import '../datasources/remote/auth_remote_data_source.dart';
import '../models/login/login_request_model.dart';
import '../models/register/register_request_model.dart';

class AuthRepositoryImpl implements AuthRepo {
  final AuthRemoteDataSource _remoteDataSource;
  final UserRepository _userRepository;

  AuthRepositoryImpl(
      this._remoteDataSource,
      this._userRepository,
      );

  @override
  Future<void> register({required RegisterRequestModel registerRequestModel}) async {
    try {
      final user = await _remoteDataSource.register(registerRequestModel);

      await _userRepository.createUser(user);
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.code);
    }
  }

  @override
  Future<void> login({required LoginRequestModel loginRequestModel}) async {
    try {
      await _remoteDataSource.login(loginRequestModel);
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.code);
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _remoteDataSource.logout();
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.code);
    }
  }

  @override
  String? get currentUserId => _remoteDataSource.currentUserId;

  @override
  Stream<bool> get authStateChanges =>
      _remoteDataSource.authStateChanges;

  @override
  bool get isAuthenticated => _remoteDataSource.isAuthenticated;
}
