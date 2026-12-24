import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'firebase_options.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'services/session_service.dart';
import 'services/notification_service.dart';
import 'package:google_fonts/google_fonts.dart';
import 'ui/sg_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );
  runApp(const SGLocatairesApp());
}

class SGLocatairesApp extends StatelessWidget {
  const SGLocatairesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SG Locataires',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0c428b),
          primary: const Color(0xFF0c428b),
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: SG.fond,
        textTheme: GoogleFonts.plusJakartaSansTextTheme(),
      ),
      home: const AuthGate(),
    );
  }
}
/// Reprend la session si « Rester connecté » était coché, sinon affiche la connexion
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  void initState() {
    super.initState();
    _demarrer();
  }

  Future<void> _demarrer() async {
    // L'animation de lancement reste visible au moins 2,6 secondes
    final attente = Future.delayed(const Duration(milliseconds: 2600));
    Widget ecran = const LoginScreen();
    try {
      final s = await SessionService.lire();
      if (s != null) {
        final user = FirebaseAuth.instance.currentUser;
        // Compte sécurisé : il doit correspondre au locataire mémorisé
        final valide = user == null || user.uid == s[0];
        final doc = await FirebaseFirestore.instance.collection('locataires').doc(s[0]).get();
        final d = doc.data();
        if (valide && doc.exists && d != null && (d['statut'] ?? 'actif') == 'actif') {
          await NotificationService.initialize(doc.id);
          ecran = DashboardScreen(
            locataireId: doc.id,
            nom: d['nom'] ?? s[1],
            telephone: d['telephone'] ?? s[2],
            appartement: d['appartement'] ?? s[3],
          );
        } else {
          await SessionService.effacer();
        }
      }
    } catch (_) {}
    await attente;
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (_, __, ___) => ecran,
        transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => const SgSplash();
}
