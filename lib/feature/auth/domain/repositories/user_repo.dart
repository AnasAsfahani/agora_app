

import '../../data/models/user/public_user_model.dart';
import '../../data/models/user/user_model.dart';

abstract class UserRepository {

  Future<void> createUser(UserModel user);

  Future<UserModel?> getUser(String uid);

  Future<void> updateUser(UserModel user);

  Future<List<PublicUserModel>> getAllUsers(String currentUserId);

}
