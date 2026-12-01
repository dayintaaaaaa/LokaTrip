import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MobileNotificationService {
  MobileNotificationService._();

  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;
  static bool get isAndroid => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<void> initialize() async {
    if (!isAndroid || _ready) return;
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('ic_notification'),
    );
    await _plugin.initialize(settings: settings);
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
    _ready = true;
  }

  static Future<void> show({required int id, required String title, required String body}) async {
    if (!isAndroid) return;
    await initialize();
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'lokatrip_updates',
          'Pembaruan LokaTrip',
          channelDescription: 'Notifikasi transaksi dan aktivitas akun LokaTrip.',
          importance: Importance.max,
          priority: Priority.high,
          icon: 'ic_notification',
        ),
      ),
    );
  }

  static Future<void> showLatestIfNew({
    required String role,
    required int id,
    required String title,
    required String body,
  }) async {
    if (!isAndroid) return;
    final preferences = await SharedPreferences.getInstance();
    final key = 'last_mobile_notification_v2_$role';
    final previous = preferences.getInt(key) ?? 0;
    if (id <= previous) return;
    try {
      await show(id: id, title: title, body: body);
      await preferences.setInt(key, id);
    } catch (error) {
      debugPrint('LokaTrip mobile notification could not be shown: $error');
    }
  }
}
