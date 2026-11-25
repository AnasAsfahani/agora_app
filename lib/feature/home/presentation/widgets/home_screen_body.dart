
import 'package:agora_app/core/di/service_locator.dart';
import 'package:agora_app/core/routes/routes.dart';
import 'package:agora_app/feature/auth/presentation/cubit/auth_cubit.dart';
import 'package:agora_app/feature/auth/presentation/cubit/contacts/contacts_cubit.dart';
import 'package:agora_app/feature/auth/presentation/cubit/contacts/contacts_state.dart';
import 'package:agora_app/feature/call/data/model/call_model.dart';
import 'package:agora_app/feature/call/data/model/create_call_request_model.dart';
import 'package:agora_app/feature/call/presentation/cubit/call_cubit.dart';
import 'package:agora_app/feature/call/presentation/cubit/call_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'contact_card.dart';
import 'home_app_bar.dart';

class HomeScreenBody extends StatelessWidget {
  const HomeScreenBody({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => getIt<AuthCubit>(),
        ),
        BlocProvider(
          create: (_) => getIt<ContactsCubit>()..getContacts(),
        ),
        BlocProvider(
          create: (_) => getIt<CallCubit>()..listenToIncomingCalls(),
        ),
      ],
      child: const _HomeScreenContent(),
    );
  }
}

class _HomeScreenContent extends StatelessWidget {
  const _HomeScreenContent();

  Future<void> _startVoiceCall(
      BuildContext context,
      String receiverId,
      ) async {
    final callCubit = context.read<CallCubit>();

    final callId = await callCubit.createCall(
      CreateCallRequestModel(
        receiverId: receiverId,
        callType: CallType.voice,
      ),
    );

    if (!context.mounted) return;

    if (callId == null) {
      final error = callCubit.state.errorMessage;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error ?? 'Could not start the call.'),
        ),
      );
      return;
    }

    context.push(
      Routes.voiceCall.replaceFirst(':callId', callId),
    );
  }

  Future<void> _acceptIncomingCall(
      BuildContext context,
      CallModel call,
      ) async {
    final callCubit = context.read<CallCubit>();

    await callCubit.acceptCall(call.callId);

    if (!context.mounted) return;

    if (callCubit.state.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(callCubit.state.errorMessage!),
        ),
      );
      return;
    }

    context.push(
      Routes.voiceCall.replaceFirst(':callId', call.callId),
    );
  }

  Future<void> _rejectIncomingCall(
      BuildContext context,
      CallModel call,
      ) async {
    final callCubit = context.read<CallCubit>();

    await callCubit.rejectCall(call.callId);

    if (!context.mounted) return;

    if (callCubit.state.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(callCubit.state.errorMessage!),
        ),
      );
    }
  }

  void _showIncomingCallDialog(
      BuildContext context,
      CallModel call,
      ) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('مكالمة صوتية واردة'),
          content: const Text(
            'لديك مكالمة صوتية واردة. هل تريد قبولها؟',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _rejectIncomingCall(context, call);
              },
              child: const Text(
                'رفض',
                style: TextStyle(color: Colors.red),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _acceptIncomingCall(context, call);
              },
              child: const Text('قبول'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CallCubit, CallState>(
      listenWhen: (previous, current) {
        return current.incomingCalls.any(
              (call) =>
          call.status == CallStatus.ringing &&
              !previous.incomingCalls.any(
                    (previousCall) => previousCall.callId == call.callId,
              ),
        );
      },
      listener: (context, state) {
        final incomingCall = state.incomingCalls.firstWhere(
              (call) => call.status == CallStatus.ringing,
        );

        _showIncomingCallDialog(context, incomingCall);
      },
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              const SizedBox(height: 30),
              const HomeAppBar(),
              GestureDetector(
                onTap: () {
                  context.read<ContactsCubit>().getContacts();
                },
                child: const Icon(Icons.refresh),
              ),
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
                              onVoiceCall: () {
                                _startVoiceCall(
                                  context,
                                  contact.uid,
                                );
                              },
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
                                context
                                    .read<ContactsCubit>()
                                    .getContacts();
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
      ),
    );
  }
}
