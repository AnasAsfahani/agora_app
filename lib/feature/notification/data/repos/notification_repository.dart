
import '../../../../core/network/api_result.dart';
import '../models/notification_pagination_response.dart';

abstract class NotificationRepository {
  Future<ApiResult<NotificationPaginationResponse>> getAllNotification({
    required int page,
    required int limit,
  });
  Future<void> sendFcmToken();
}
