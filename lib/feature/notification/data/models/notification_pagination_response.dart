
import '../../../../core/models/links.dart';
import '../../../../core/models/meta.dart';
import 'notification_model/notification_model.dart';

class NotificationPaginationResponse {
  List<NotificationModel> items;
  Meta? meta;
  Links? links;

  NotificationPaginationResponse({
    required this.items,
    required this.meta,
    required this.links,
  });

  @override
  String toString() {
    return 'ProductPaginationResponse(items: $items, meta: $meta, links: $links)';
  }

  factory NotificationPaginationResponse.fromJson(Map<String, dynamic> json) {
    return NotificationPaginationResponse(
      items:
          (json['items'] as List<dynamic>?)
              ?.map(
                (item) =>
                    NotificationModel.fromJson(item as Map<String, dynamic>),
              )
              .toList() ??
          [],
      meta: Meta.fromJson(json['meta'] as Map<String, dynamic>),
      links: Links.fromJson(json['links'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() => {
    'items': items.map((e) => e.toJson()).toList(),
    'meta': meta?.toJson(),
    'links': links?.toJson(),
  };
}
