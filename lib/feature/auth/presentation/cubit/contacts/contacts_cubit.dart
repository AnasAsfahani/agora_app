
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:agora_app/feature/auth/domain/repositories/auth_repo.dart';
import 'package:agora_app/feature/auth/domain/repositories/user_repo.dart';

import 'contacts_state.dart';

class ContactsCubit extends Cubit<ContactsState> {
  final AuthRepo _authRepo;
  final UserRepository _userRepository;

  ContactsCubit(
      this._authRepo,
      this._userRepository,
      ) : super(const ContactsState.initial());

  Future<void> getContacts() async {
    emit(const ContactsState.loading());

    try {
      final currentUserId = _authRepo.currentUserId;
      print(currentUserId);

      if (currentUserId == null) {
        emit(const ContactsState.error('User is not authenticated'));
        return;
      }

      final contacts = await _userRepository.getAllUsers(currentUserId);
      print(contacts) ;

      emit(ContactsState.loaded(contacts));
    } catch (e) {
      emit(ContactsState.error(e.toString()));
    }
  }
}
