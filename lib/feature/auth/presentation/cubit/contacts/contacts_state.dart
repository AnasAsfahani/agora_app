
import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:agora_app/feature/auth/data/models/user/public_user_model.dart';

part 'contacts_state.freezed.dart';

@freezed
sealed class ContactsState with _$ContactsState {
  const factory ContactsState.initial() = ContactsInitial;

  const factory ContactsState.loading() = ContactsLoading;

  const factory ContactsState.loaded(
      List<PublicUserModel> contacts,
      ) = ContactsLoaded;

  const factory ContactsState.error(String message) = ContactsError;
}
