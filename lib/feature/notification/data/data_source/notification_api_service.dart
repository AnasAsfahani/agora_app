import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../../../core/network/api_constants.dart';
import '../models/notification_pagination_response.dart';

part 'notification_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl2)
abstract class NotificationsApiService {
  factory NotificationsApiService(Dio dio, {String? baseUrl}) =
      _NotificationsApiService;
  @GET(ApiConstants.notifications)
  Future<NotificationPaginationResponse> getAllNotifications(
    @Query('page') int page,
    @Query('limit') int limit,
  );
  @POST(ApiConstants.baseUrl2)
  Future<void> sendFcmToken({
    @Body() required Map<String, dynamic> body,
  });
}
