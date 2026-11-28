import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../data/models/notification_model/notification_model.dart';
import '../../manager/cubit/notification_cubit.dart';
import 'empty_notification_widget.dart';
import 'notification_list_tile.dart';

class NotificationsViewBody extends StatefulWidget {
  const NotificationsViewBody({super.key});

  @override
  State<NotificationsViewBody> createState() => _NotificationsViewBodyState();
}

class _NotificationsViewBodyState extends State<NotificationsViewBody> {
  late ScrollController _scrollController;
  late NotificationCubit cubit;
  @override
  void initState() {
    _scrollController = ScrollController();
    cubit = context.read<NotificationCubit>();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent &&
          cubit.hasMore &&
          cubit.state is! NotificationLoading &&
          cubit.state is! NotificationPaginationLoading) {
        cubit.getAllNotification(fromPagination: true);
      }
    });
    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      backgroundColor: Colors.white,
      onRefresh: () async {
        context.read<NotificationCubit>().currentPage = 1;
        await context.read<NotificationCubit>().getAllNotification();
      },
      child: Column(
        children: [

          Expanded(
            child: BlocBuilder<NotificationCubit, NotificationState>(
              builder: (context, state) {
                return state is NotificationLoading
                    ? Skeletonizer(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemBuilder:
                            (context, index) => NotificationListTile(
                              model: NotificationModel.empty(),
                            ),
                      ),
                    )
                    : state is NotificationFailure
                    ? SizedBox()


                // CustomErrorWidget(
                //       errMessage: state.errMessage,
                //       onTap: () async {
                //         cubit.currentPage = 1;
                //         await cubit.getAllNotification();
                //       },
                //     )
                    : cubit.notifications.isEmpty
                    ? const EmptyNotificationWidget()
                    : Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                      ),

                        child: ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          controller: _scrollController,
                          itemCount:
                              state is NotificationPaginationLoading
                                  ? cubit.notifications.length + 1
                                  : cubit.notifications.length,
                          itemBuilder: (context, index) {
                            final isLastItemLoader =
                                index >= cubit.notifications.length;

                            return  NotificationListTile(
                                            model: cubit.notifications[index],
                                          );



                          },
                        ),

                    );
              },
            ),
          ),
        ],
      ),
    );
  }
}
