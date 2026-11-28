import 'package:flutter/material.dart';

import '../../../data/models/notification_model/notification_model.dart';

class NotificationListTile extends StatelessWidget {
  const NotificationListTile({super.key, required this.model});
  final NotificationModel model;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          margin: EdgeInsets.symmetric(vertical: 8),
          child: ListTile(
            horizontalTitleGap: 8,
            minVerticalPadding: 0,
            contentPadding: const EdgeInsets.all(0),

            // leading: Image.asset(
            //   Assets,
            //   fit: BoxFit.cover,
            //   width: 30,
            // ),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    model.title ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(height: 8),
                // Text(
                //   (model.createdAt?.formatLocalized(
                //         context.currentLocale.languageCode,
                //       ) ??
                //       ''),
                //   style: TextStyles.font10Regular().copyWith(
                //     color: context.colorScheme.secondary,
                //   ),
                //   maxLines: 3,
                //   overflow: TextOverflow.ellipsis,
                // ),
              ],
            ),

            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(model.body ?? ""),
            ),
          ),
        ),
        Divider(indent: 30, endIndent: 30),
      ],
    );
  }
}
