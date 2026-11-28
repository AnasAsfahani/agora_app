import 'dart:developer';

import 'package:agora_app/core/network/api_result.dart';
import 'package:meta/meta.dart';

import '../../../../../core/cubits/base_cubit/base_cubit.dart';
import '../../../../../core/di/service_locator.dart';
import '../../../data/models/notification_model/notification_model.dart';
import '../../../data/repos/notification_repository.dart';

part 'notification_state.dart';

class NotificationCubit extends BaseCubit<NotificationState> {
  NotificationCubit() : super(NotificationInitial());
  final NotificationRepository notificationRepository =
      getIt.get<NotificationRepository>();
  int currentPage = 1;
  bool hasMore = false;
  List<NotificationModel> notifications = [];
  Future<void> getAllNotification({bool fromPagination = false}) async {
    try {
      if (state is NotificationLoading ||
          state is NotificationPaginationLoading) {
        return;
      }
      if (fromPagination) {
        safeEmit(NotificationPaginationLoading());
      } else {
        safeEmit(NotificationLoading());
      }
      if (currentPage == 1) {
        notifications.clear();
      }
      final data = await notificationRepository.getAllNotification(
        page: currentPage,
        limit: 15,
      );
      data.when(
        failure: (errorModel) {
          if (fromPagination) {
            safeEmit(
              NotificationPaginationFailure(errMessage: errorModel.message),
            );
          } else {
            safeEmit(NotificationFailure(errMessage: errorModel.message));
          }
        },
        success: (data) {
          notifications.addAll(data?.items ?? []);
          hasMore =
              ((data?.meta?.currentPage ?? 0) < (data?.meta?.totalPages ?? 0));
          if (hasMore) currentPage++;
          safeEmit(NotificationSuccess());
        },
      );
    } on Exception catch (e) {
      log('e: $e');
      if (fromPagination) {
        safeEmit(NotificationPaginationFailure(errMessage: e.toString()));
      } else {
        safeEmit(NotificationFailure(errMessage: e.toString()));
      }
    }
  }
}
