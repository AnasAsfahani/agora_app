import 'package:flutter/material.dart';

class EmptyNotificationWidget extends StatelessWidget {
  const EmptyNotificationWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: SizedBox(
        width: MediaQuery.sizeOf(context).width,
        height: MediaQuery.sizeOf(context).height - 200,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("No Nottfication"),

          ],
        ),
      ),
    );
  }
}
