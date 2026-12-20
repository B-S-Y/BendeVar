import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Telefonun bildirim çubuğuna yerel bildirim (yeni mesaj). Sunucu kodu
/// (Cloud Functions / FCM) ücretli plan istediği için bildirimi uygulama
/// kendisi gösterir: uygulama açıkken ya da arka planda çalışırken gelir,
/// tamamen kapatılmışsa gelmez.
class LocalNotifier {
  LocalNotifier({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  /// Android bildirim kanalı (Ayarlar → Bildirimler'de görünen ad dışarıdan).
  static const String messagesChannel = 'messages';

  /// Küçük bildirim ikonu (uygulama ikonu).
  static const String icon = '@mipmap/ic_launcher';

  bool _ready = false;

  /// Eklentiyi kurar; bildirime dokununca [onTap] yükle (payload) çağrılır.
  Future<void> init({required void Function(String payload) onTap}) async {
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings(icon),
        ),
        onDidReceiveNotificationResponse: (r) {
          final p = r.payload;
          if (p != null && p.isNotEmpty) onTap(p);
        },
      );
      _ready = true;
    } catch (e) {
      debugPrint('[bildirim] kurulamadı: $e');
    }
  }

  /// Android 13+ bildirim izni (bir kez sorulur).
  Future<void> requestPermission() async {
    if (!_ready) return;
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    } catch (e) {
      debugPrint('[bildirim] izin: $e');
    }
  }

  /// Yeni mesaj bildirimi. Aynı [id] ile gelen yeni mesaj öncekinin yerine
  /// geçer (sohbet başına tek bildirim).
  Future<void> showMessage({
    required int id,
    required String title,
    required String body,
    required String payload,
    required String channelName,
  }) async {
    if (!_ready) return;
    try {
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        payload: payload,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            messagesChannel,
            channelName,
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
      );
    } catch (e) {
      debugPrint('[bildirim] gösterilemedi: $e');
    }
  }
}
