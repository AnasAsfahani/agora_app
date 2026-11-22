import 'package:agora_app/feature/auth/presentation/cubit/auth_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/service_locator.dart';
import '../../../auth/presentation/cubit/contacts/contacts_cubit.dart';
import '../../../auth/presentation/cubit/contacts/contacts_state.dart';
import 'contact_card.dart';
import 'home_app_bar.dart';

class HomeScreenBody extends StatelessWidget {
  const HomeScreenBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt.get<AuthCubit>(),
      child: BlocProvider(
        create: (_) => getIt<ContactsCubit>()..getContacts(),
        child: const _HomeScreenContent(),
      ),
    );
  }
}

class _HomeScreenContent extends StatelessWidget {
  const _HomeScreenContent();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            const SizedBox(height: 30),

            const HomeAppBar(),

            const SizedBox(height: 20),

            Expanded(
              child: BlocBuilder<ContactsCubit, ContactsState>(
                builder: (context, state) {
                  return state.when(
                    initial: () => const SizedBox.shrink(),

                    loading: () => const Center(
                      child: CircularProgressIndicator(),
                    ),

                    loaded: (contacts) {
                      if (contacts.isEmpty) {
                        return const Center(
                          child: Text('No contacts found'),
                        );
                      }

                      return ListView.builder(
                        itemCount: contacts.length,
                        itemBuilder: (context, index) {
                          final contact = contacts[index];

                          return ContactCard(
                            name: contact.name,
                            subtitle: 'Available',
                            imageUrl: contact.photoUrl != null &&
                                contact.photoUrl!.isNotEmpty
                                ? contact.photoUrl!
                                : 'https://i.pravatar.cc/150?u=${contact.uid}',
                          );
                        },
                      );
                    },

                    error: (message) => Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 35,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            message,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            onPressed: () {
                              context.read<ContactsCubit>().getContacts();
                            },
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
