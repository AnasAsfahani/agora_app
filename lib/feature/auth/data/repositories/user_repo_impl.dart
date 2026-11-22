
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/repositories/user_repo.dart';
import '../datasources/remote/user_remote_data_source.dart';
import '../models/user/public_user_model.dart';
import '../models/user/user_model.dart';

class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource _remoteDataSource;

  UserRepositoryImpl(this._remoteDataSource);

  @override
  Future<void> createUser(UserModel user) async {
    try {
      await _remoteDataSource.createUser(user);
    } on FirebaseException catch (e) {
      throw Exception('Failed to create user profile: ${e.message}');
    }
  }

  @override
  Future<UserModel?> getUser(String uid) async {
    try {
      return await _remoteDataSource.getUser(uid);
    } on FirebaseException catch (e) {
      throw Exception('Failed to get user profile: ${e.message}');
    }
  }

  @override
  Future<void> updateUser(UserModel user) async {
    try {
      await _remoteDataSource.updateUser(user);
    } on FirebaseException catch (e) {
      throw Exception('Failed to update user profile: ${e.message}');
    }
  }

  @override
  Future<List<PublicUserModel>> getAllUsers(String currentUserId) async {
    try {
      return await _remoteDataSource.getAllUsers(currentUserId);
    } on FirebaseException catch (e) {
      throw Exception('Failed to get contacts: ${e.message}');
    }
  }
}
