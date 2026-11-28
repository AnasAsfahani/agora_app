import 'dart:developer';
import 'dart:io';

import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/service/notification_service.dart';
import '../data_source/notification_api_service.dart';
import '../models/notification_pagination_response.dart';
import 'notification_repository.dart';


class NotificationRepositoryImplementatio implements NotificationRepository {
  final NotificationsApiService notificationsApiService;

  NotificationRepositoryImplementatio({required this.notificationsApiService});
  @override
  Future<ApiResult<NotificationPaginationResponse>> getAllNotification({
    required int page,
    required int limit,
  }) async {
    try {
      final response = await notificationsApiService.getAllNotifications(
        page,
        limit,
      );
      return ApiResult.success(response);
    } catch (e) {
      return ApiResult.failure(ApiErrorHandler.handle(e));
    }
  }

  @override
  Future<void> sendFcmToken() async {
    try {
      final String deviceToken = await NotificationService.getDeviceToken();
      await notificationsApiService.sendFcmToken(
        body: {"registrationId": deviceToken, "type": getCurrentPlatform()},
      );
      log('send FcmToken =======================> successed');
    } catch (e) {
      log(ApiErrorHandler.handle(e).message);
    }
  }

  String getCurrentPlatform() {
    return Platform.isAndroid
        ? 'android'
        : Platform.isIOS
        ? "ios"
        : 'android';
  }
}
