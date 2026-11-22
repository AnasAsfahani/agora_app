
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../data/models/user/user_model.dart';
part 'user_state.freezed.dart';

@freezed
sealed class UserState with _$UserState {
  const factory UserState.initial() = UserInitial;

  const factory UserState.loading() = UserLoading;

  const factory UserState.loaded(UserModel user) = UserLoaded;

  const factory UserState.error(String message) = UserError;

  const factory UserState.notFound() = UserNotFound;
}
