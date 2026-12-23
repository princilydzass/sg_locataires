import 'package:app_badge_plus/app_badge_plus.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Pastille sur l'icône de l'appli et nettoyage des notifications système.
class BadgeService {
  BadgeService._();

  static Future<void> mettreAJour(int nonLus) async {
    try {
      if (await AppBadgePlus.isSupported()) {
        await AppBadgePlus.updateBadge(nonLus);
      }
    } catch (_) {}
  }

  /// À appeler quand le locataire a lu ses avertissements
  static Future<void> toutEffacer() async {
    try {
      await FlutterLocalNotificationsPlugin().cancelAll();
    } catch (_) {}
    await mettreAJour(0);
  }
}
