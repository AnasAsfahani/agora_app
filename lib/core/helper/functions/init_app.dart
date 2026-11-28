import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../../firebase_options.dart';
import '../../di/service_locator.dart';
import '../../service/notification_service.dart';
import '../custom_bloc_observer.dart';
import 'package:firebase_messaging/firebase_messaging.dart';



Future<void> initApp() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  FirebaseMessaging.onBackgroundMessage(
    firebaseMessagingBackgroundHandler,
  );

  await FlutterCallkitIncoming.requestNotificationPermission({
    "title": "Notification Permission",
    "rationaleMessagePermission":
    "Notification permission is required for incoming calls.",
    "postNotificationMessageRequired":
    "Please allow notification permission.",
  });

  final canUseFullScreenIntent =
  await FlutterCallkitIncoming.canUseFullScreenIntent();

  if (!canUseFullScreenIntent) {
    await FlutterCallkitIncoming.requestFullIntentPermission();
  }
  Bloc.observer = CustomBlocObserver();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      systemNavigationBarColor: Colors.transparent,
      statusBarColor: Colors.transparent,
    ),
  );

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  await dotenv.load(fileName: ".env");

  await setup();

  await NotificationService.initFirebaseService();
}
