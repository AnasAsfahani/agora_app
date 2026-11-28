
import 'dart:async';
import 'dart:developer';

import 'package:agora_app/core/di/service_locator.dart';
import 'package:agora_app/core/network/api_result.dart';
import 'package:agora_app/feature/auth/data/datasources/remote/user_remote_data_source.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_callkit_incoming/entities/call_event.dart';
import '../../feature/call/domain/repo/call_repository.dart';
import '../../firebase_options.dart';
import '../cubits/cubit/notification_cubit.dart';
import '../models/app_norification_model.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:flutter_callkit_incoming/entities/entities.dart';
import 'package:uuid/uuid.dart';

import '../routes/app_navigator.dart';
import '../routes/app_router.dart';
import '../routes/routes.dart';

// Must be a top-level function.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(
    RemoteMessage message,
    ) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  log('========== FCM BACKGROUND RECEIVED ==========');
  log('Message ID: ${message.messageId}');
  log('Message Data: ${message.data}');
  log('Message Notification: ${message.notification}');

  // if (message.data.containsKey('callId')) {
  //   log('INCOMING CALL DETECTED IN BACKGROUND');
  //
  //   await NotificationService.showIncomingCall(message);
  // }

  log('=============================================');
}
class NotificationService {
  static StreamSubscription<User?>? _authSubscription;
  static StreamSubscription<String>? _tokenSubscription;

  static final FlutterLocalNotificationsPlugin
  _localNotifications = FlutterLocalNotificationsPlugin();
  static bool _isInitialized = false;

  static Future<void> initFirebaseService() async {
    if (_isInitialized) {
      log('Notification service already initialized. Skipping.');
      return;
    }

    _isInitialized = true;

    try {
      log('Starting Firebase notification service...');

      listenToCallEvents();

      await initLocalNotifications();
      await registerFcmToken();

      listenToNotification();

      log('Firebase notification service started');
    } catch (error, stackTrace) {
      _isInitialized = false;

      log(
        'Failed to initialize notification service',
        error: error,
        stackTrace: stackTrace,
      );

      rethrow;
    }
  }
  static StreamSubscription<CallEvent?>? _callEventSubscription;



  static void listenToCallEvents() {
    log('CALLKIT LISTENER INITIALIZING');

    _callEventSubscription?.cancel();

    _callEventSubscription =
        FlutterCallkitIncoming.onEvent.listen(
              (event) async {
            if (event == null) return;

            log('========== CALLKIT EVENT ==========');
            log('Event Name: ${event.eventName}');
            log('Runtime Type: ${event.runtimeType}');

            // --------------------------------------------------
            // CALL DECLINED
            // --------------------------------------------------
            if (event is CallEventActionCallDecline) {
              final callParams = event.callKitParams;
              final extra = callParams.extra;

              final callId = extra?['callId']?.toString();
              final callerId = extra?['callerId']?.toString();
              final receiverId = extra?['receiverId']?.toString();

              log('CALL DECLINED');
              log('Call UUID: ${callParams.id}');
              log('Firestore Call ID: $callId');
              log('Caller ID: $callerId');
              log('Receiver ID: $receiverId');
              log('Extra: $extra');

              if (callId != null && callId.isNotEmpty) {
                await _updateCallStatusFromCallKit(
                  callId: callId,
                  accepted: false,
                );
              } else {
                log('DECLINE ERROR: Call ID is missing.');
              }
            }

            // --------------------------------------------------
            // CALL ACCEPTED
            // --------------------------------------------------
            if (event is CallEventActionCallAccept) {
              final callParams = event.callKitParams;
              final extra = callParams.extra;

              final callId = extra?['callId']?.toString();

              log('CALL ACCEPTED');
              log('Call UUID: ${callParams.id}');
              log('Firestore Call ID: $callId');
              log('Extra: $extra');

              if (callId != null && callId.isNotEmpty) {
                final accepted = await _updateCallStatusFromCallKit(
                  callId: callId,
                  accepted: true,
                );

                if (accepted) {
                  _openCallScreen(callId);
                } else {
                  log('CALL ACCEPT FAILED: Navigation cancelled.');
                }
              } else {
                log('ACCEPT ERROR: Call ID is missing.');
              }
            }

            log('===================================');
          },
          onError: (error, stackTrace) {
            log(
              'CALLKIT STREAM ERROR',
              error: error,
              stackTrace: stackTrace,
            );
          },
        );

    log('CALLKIT LISTENER REGISTERED');
  }
  static final Set<String> _openedCallIds = {};

  static void _openCallScreen(String callId) {
    if (!_openedCallIds.add(callId)) {
      log('CALL SCREEN ALREADY OPENED: $callId');
      return;
    }

    final navigatorState = navigatorKey.currentState;

    log('========== NAVIGATION DEBUG ==========');
    log('Call ID: $callId');
    log('Navigator mounted: ${navigatorState?.mounted}');
    log('Router location: ${AppRouter.router.routeInformationProvider.value.uri}');
    log('======================================');

    try {
      final path = Routes.voiceCall.replaceFirst(':callId', callId);

      AppRouter.router.push(path);

      log('CALL ROUTE PUSH REQUESTED: $path');
    } catch (error, stackTrace) {
      _openedCallIds.remove(callId);

      log(
        'CALL SCREEN NAVIGATION ERROR',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  static Future<bool> _updateCallStatusFromCallKit({
    required String callId,
    required bool accepted,
  }) async {
    try {
      final repository = getIt<CallRepository>();

      final result = accepted
          ? await repository.acceptCall(callId)
          : await repository.rejectCall(callId);

      return result.when(
        success: (_) {
          log(
            accepted
                ? 'CALL ACCEPTED: Firestore status updated successfully.'
                : 'CALL REJECTED: Firestore status updated successfully.',
          );

          return true;
        },
        failure: (error) {
          log('FAILED TO UPDATE CALL STATUS: ${error.message}');
          return false;
        },
      );
    } catch (error, stackTrace) {
      log(
        'CALL STATUS UPDATE ERROR',
        error: error,
        stackTrace: stackTrace,
      );

      return false;
    }
  }
  static Future<void> initLocalNotifications() async {
    const AndroidInitializationSettings androidInit =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initSettings =
    InitializationSettings(
      android: androidInit,
    );

    await _localNotifications.initialize(initSettings);
  }

  static Future<void> showLocalNotification(
      RemoteMessage message,
      ) async {
    const AndroidNotificationDetails androidDetails =
    AndroidNotificationDetails(
      'default_channel_id',
      'Default Channel',
      channelDescription: 'Channel for default notifications',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const NotificationDetails platformDetails =
    NotificationDetails(
      android: androidDetails,
    );

    final title = message.notification?.title ??
        message.data['callerName'] ??
        'Incoming Call';

    final body = message.notification?.body ??
        'Incoming ${message.data['callType'] ?? ''} call';

    await _localNotifications.show(
      message.hashCode,
      title,
      body,
      platformDetails,
      payload: message.data.toString(),
    );
  }

  static void listenToNotification() {
    // FOREGROUND
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      log('FCM FOREGROUND: ${message.data}');

      if (message.data.containsKey('callId')) {
        await showIncomingCall(message);
        return;
      }

      if (message.notification != null) {
        final model =
        AppNotificationModel.fromRemoteMessage(message);

        getIt<AppNotificationCubit>().emitNotification(model);

        await showLocalNotification(message);
      }
    });

    // APP OPENED FROM TERMINATED STATE
    FirebaseMessaging.instance.getInitialMessage().then(
          (RemoteMessage? message) {
        if (message != null) {
          log('App opened from terminated state');
          log('Initial Message Data: ${message.data}');
        }
      },
    );

    // APP OPENED FROM BACKGROUND STATE
    FirebaseMessaging.onMessageOpenedApp.listen(
          (RemoteMessage message) {
        log('App opened from background notification');
        log('Opened Message Data: ${message.data}');
      },
    );
  }

  static Future<void> showIncomingCall(
      RemoteMessage message,
      ) async {
    final data = message.data;

    final callId = data['callId']?.toString();
    final callerName = data['callerName']?.toString() ?? 'Unknown';
    final callerPhotoUrl = data['callerPhotoUrl']?.toString();
    final callType = data['callType']?.toString() ?? 'voice';

    if (callId == null || callId.isEmpty) {
      log('Incoming call ignored: missing callId');
      return;
    }

    final params = CallKitParams(
      id: const Uuid().v4(),
      nameCaller: callerName,
      appName: 'Agora',
      avatar: callerPhotoUrl,
      handle: callerName,
      type: callType == 'video' ? 1 : 0,
      duration: 30000,
      extra: <String, dynamic>{
        'callId': callId,
        'callerId': data['callerId'],
        'receiverId': data['receiverId'],
        'callType': callType,
      },
      android: const AndroidParams(
        isCustomNotification: true,
        isShowLogo: false,
        ringtonePath: 'system_ringtone_default',
        backgroundColor: '#159C7C',
        actionColor: '#FFFFFF',
        textColor: '#FFFFFF',
        incomingCallNotificationChannelName: 'Incoming Calls',
      ),
      ios: const IOSParams(
        supportsVideo: true,
        handleType: 'generic',
      ),
    );

    await FlutterCallkitIncoming.showCallkitIncoming(params);
    log('========== SHOW INCOMING CALL ==========');
    log('FCM Message ID: ${message.messageId}');
    log('Firestore Call ID: $callId');
    log('Call Type: $callType');
    log('========================================');

    log('CallKit incoming UI displayed for $callId');
  }

  static Future<String> getDeviceToken() async {
    final token = await FirebaseMessaging.instance.getToken();

    if (token != null) {
      return token;
    }

    throw Exception('Failed to get FCM device token');
  }

  static Future<void> registerFcmToken() async {
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser != null) {
      await _saveTokenForUser(currentUser);
    }

    await _authSubscription?.cancel();

    _authSubscription =
        FirebaseAuth.instance.authStateChanges().listen(
              (user) async {
            if (user != null) {
              await _saveTokenForUser(user);
            }
          },
        );

    await _tokenSubscription?.cancel();

    _tokenSubscription =
        FirebaseMessaging.instance.onTokenRefresh.listen(
              (newToken) async {
            final user = FirebaseAuth.instance.currentUser;

            if (user != null) {
              await getIt<UserRemoteDataSource>().saveFcmToken(
                user.uid,
                newToken,
              );

              log('FCM token refreshed and saved');
            }
          },
        );
  }

  static Future<void> _saveTokenForUser(User user) async {
    try {
      final token = await FirebaseMessaging.instance.getToken();

      if (token == null) {
        log('FCM token is null');
        return;
      }

      await getIt<UserRemoteDataSource>().saveFcmToken(
        user.uid,
        token,
      );

      log('FCM token saved for authenticated user');
    } catch (error, stackTrace) {
      log(
        'Failed to save FCM token',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
