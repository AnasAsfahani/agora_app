import 'package:agora_app/feature/notification/presentation/views/widgets/notifications_view_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../manager/cubit/notification_cubit.dart';

class NotificationsView extends StatefulWidget {
  const NotificationsView({super.key});

  @override
  State<NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<NotificationsView> {
  late final NotificationCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = NotificationCubit();

    // isGuestMode().then((isGuest) {
    // if (!isGuest) {
    _cubit.getAllNotification();
    //   }
    // });
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        body: RefreshIndicator(
          backgroundColor: Colors.white,
          onRefresh: () async {
            _cubit.currentPage = 1;
            await _cubit.getAllNotification();
          },
          child: const NotificationsViewBody(),
        ),
      ),
    );
  }
}
