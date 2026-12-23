import 'package:shared_preferences/shared_preferences.dart';

/// Session « Rester connecté » : garde l'identité du locataire sur le téléphone.
class SessionService {
  SessionService._();

  static const _cle = 'session_locataire';

  static Future<void> enregistrer({
    required String locataireId,
    required String nom,
    required String telephone,
    required String appartement,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_cle, [locataireId, nom, telephone, appartement]);
  }

  /// Retourne [locataireId, nom, telephone, appartement] ou null
  static Future<List<String>?> lire() async {
    final prefs = await SharedPreferences.getInstance();
    final v = prefs.getStringList(_cle);
    return (v != null && v.length == 4 && v[0].isNotEmpty) ? v : null;
  }

  static Future<void> effacer() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cle);
  }
}
