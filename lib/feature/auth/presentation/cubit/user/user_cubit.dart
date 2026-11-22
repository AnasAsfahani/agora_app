
import 'package:agora_app/feature/auth/domain/repositories/auth_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/user_repo.dart';
import 'user_state.dart';

class UserCubit extends Cubit<UserState> {
  final AuthRepo _authRepository;
  final UserRepository _userRepository;

  UserCubit(
      this._authRepository,
      this._userRepository,
      ) : super(const UserState.initial());

  Future<void> getCurrentUser() async {
    emit(const UserState.loading());

    try {
      final uid = _authRepository.currentUserId;

      if (uid == null) {
        emit(const UserState.notFound());
        return;
      }

      final user = await _userRepository.getUser(uid);

      if (user == null) {
        emit(const UserState.notFound());
        return;
      }

      emit(UserState.loaded(user));
    } catch (e) {
      emit(UserState.error(e.toString()));
    }
  }
}
