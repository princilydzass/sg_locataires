import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

@pragma('vm:entry-point')
Future<void> _onBackgroundMessage(RemoteMessage message) async {
  debugPrint('Message reçu en background — type: ${message.data['type']}');
}

class NotificationService {
  NotificationService._();

  static Future<void> initialize(String locataireId) async {
    final messaging = FirebaseMessaging.instance;

    FirebaseMessaging.onBackgroundMessage(_onBackgroundMessage);

    await messaging.requestPermission(alert: true, badge: true, sound: true);

    // Canal haute priorité créé nativement dans MainActivity.kt (Android 8+)
    // Le canal "high_importance_channel" est déclaré dans AndroidManifest.xml

    // App au premier plan
    FirebaseMessaging.onMessage.listen((message) {
      debugPrint('Message reçu en foreground — type: ${message.data['type']}');
    });

    // App en arrière-plan : notification tapée
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      debugPrint('Notification ouverte (background) — type: ${message.data['type']}');
    });

    // App fermée : notification tapée qui ouvre l'app
    final initialMessage = await messaging.getInitialMessage();
    if (initialMessage != null) {
      debugPrint('Notification ouverte (app fermée) — type: ${initialMessage.data['type']}');
    }

    final token = await messaging.getToken();
    debugPrint('FCM Token: $token');

    if (token != null) {
      await FirebaseFirestore.instance
          .collection('locataires')
          .doc(locataireId)
          .update({'fcmToken': token});
    }
  }
}
