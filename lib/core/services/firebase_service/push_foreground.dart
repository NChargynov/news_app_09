import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:injectable/injectable.dart';
import 'package:talker_flutter/talker_flutter.dart';

@LazySingleton()
class PushForeground {
  const PushForeground({
    required this.firebaseMessaging,
    required this.localNotifications,
    required this.talker,
  });

  final FirebaseMessaging firebaseMessaging;
  final FlutterLocalNotificationsPlugin localNotifications;
  final Talker talker;

  static const AndroidNotificationChannel _androidChannel =
  AndroidNotificationChannel(
    'news_app_push_channel',
    'News App Push Notifications',
    description: 'System notifications for Firebase Cloud Messaging.',
    importance: Importance.high,
  );


  Future<void> initialize() async{
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initializationSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await localNotifications.initialize(settings: initializationSettings);

    await localNotifications
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
    >()
        ?.createNotificationChannel(_androidChannel);

    await firebaseMessaging.setForegroundNotificationPresentationOptions(
      alert: false,
      badge: false,
      sound: false,
    );

    FirebaseMessaging.onMessage.listen((message){

      print("shamal ${message.notification?.title}");

      talker.info(
        'Push message received. '
            'source=foreground, messageId=${message.messageId}, '
            'title=${message.notification?.title}, '
            'body=${message.notification?.body}, '
            'data=${message.data}',
      );
      _showLocalNotification(message);
    });
  }

  Future<void> _showLocalNotification(RemoteMessage message) async{
    final notification = message.notification;

    final title = notification?.title;
    final body = notification?.body;
    final android = notification?.android;

    await localNotifications.show(
      // id нужен Android/iOS для идентификации notification.
      // hashCode сообщения достаточно для простого demo-сценария.
      id: message.hashCode,
      title: title ?? 'News App',
      body: body ?? '',
      notificationDetails: NotificationDetails(
        // Настройки Android-уведомления: канал, priority, importance, icon.
        android: AndroidNotificationDetails(
          _androidChannel.id,
          _androidChannel.name,
          channelDescription: _androidChannel.description,
          icon: android?.smallIcon,
          importance: Importance.high,
          priority: Priority.high,
        ),
        // Настройки iOS-уведомления: показать alert, badge и sound.
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: message.messageId,
    );
  }
}
