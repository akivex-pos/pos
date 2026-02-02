import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../screens/admin/inventory_management_screen.dart';
import 'navigation_service.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("Handling a background message: ${message.messageId}");
}

class FirebaseMessagingService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  Future<void> initialize() async {
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Foreground message received:');
      if (message.notification != null) {
        _showForegroundAlert(message);
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('Message clicked!');
      _handleDeepLink(message.data);
    });
  }

  Future<void> requestPermissionAndGetToken() async {
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('User granted permission');
      await _getToken();
    } else {
      print('User declined or has not accepted permission');
    }
  }

  Future<void> _getToken() async {
    try {
      String? token;
      if (kIsWeb) {
        token = await _messaging.getToken(
          vapidKey: "BKJJOdasDEPfR2HZ_gsVOBB5Jls_YPsflSFJa7n53PbjA-Ut-ar0DwMO1w2Tk7g5fV0uiRVmzNoNsYcGkh_KfFA",
        );
      } else {
        token = await _messaging.getToken();
      }
      print("FCM Token: $token");
      // Aquí enviarías el token a tu backend
    } catch (e) {
      print("Error getting FCM token: $e");
    }
  }

  void _handleDeepLink(Map<String, dynamic> data) {
    final context = NavigationService.navigatorKey.currentContext;
    if (context == null || !context.mounted) return;

    final productId = data['productId'];
    if (productId != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => InventoryManagementScreen(highlightProductId: productId.toString()),
        ),
      );
    }
  }

  void _showForegroundAlert(RemoteMessage message) {
    final context = NavigationService.navigatorKey.currentContext;
    if (context == null || !context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message.notification?.title ?? 'Alerta', style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(message.notification?.body ?? 'Tienes una nueva notificación.'),
          ],
        ),
        backgroundColor: Colors.orange.shade800,
        duration: const Duration(seconds: 6),
        action: SnackBarAction(
          label: 'VER',
          textColor: Colors.white,
          onPressed: () => _handleDeepLink(message.data),
        ),
      ),
    );
  }
}
