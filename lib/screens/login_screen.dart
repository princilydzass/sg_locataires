import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/session_service.dart';
import '../ui/sg_ui.dart';
import 'dashboard_screen.dart';
import '../services/notification_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _resterConnecte = true;

  void _login() async {
    if (_phoneController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez remplir tous les champs')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 1. Connexion sécurisée : compte Firebase créé par l'agence (téléphone + code)
      final telephone = _phoneController.text.trim();
      final code = _passwordController.text.trim();
      final chiffres = telephone.replaceAll(RegExp(r'[^0-9]'), '');
      try {
        final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: '$chiffres@locataire.sgconsultingimmo.app',
          password: '$code#SG',
        );
        final snap = await FirebaseFirestore.instance.collection('locataires').doc(cred.user!.uid).get();
        final d = snap.data();
        if (snap.exists && d != null && (d['statut'] ?? 'actif') == 'actif') {
          await NotificationService.initialize(snap.id);
          if (_resterConnecte) {
            await SessionService.enregistrer(
              locataireId: snap.id, nom: d['nom'] ?? '', telephone: d['telephone'] ?? '', appartement: d['appartement'] ?? '');
          }
          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => DashboardScreen(
                locataireId: snap.id,
                nom: d['nom'] ?? '',
                telephone: d['telephone'] ?? '',
                appartement: d['appartement'] ?? '',
              ),
            ),
          );
          return;
        }
        await FirebaseAuth.instance.signOut();
      } on FirebaseAuthException catch (_) {
        // Compte pas encore créé par l'agence : on passe à l'ancienne vérification
      }

      // 2. Ancienne vérification (période de transition)
      final query = await FirebaseFirestore.instance
          .collection('locataires')
          .where('telephone', isEqualTo: _phoneController.text.trim())
          .where('statut', isEqualTo: 'actif')
          .limit(1)
          .get();

      if (query.docs.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Numéro de téléphone introuvable'),
              backgroundColor: Colors.red,
            ),
          );
        }
        setState(() => _isLoading = false);
        return;
      }

      final doc = query.docs.first;
      final data = doc.data();

      // Vérification du mot de passe
      if (data['motDePasse'] != _passwordController.text.trim()) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Mot de passe incorrect'),
              backgroundColor: Colors.red,
            ),
          );
        }
        setState(() => _isLoading = false);
        return;
      }

      // Connexion réussie
      await NotificationService.initialize(doc.id);
      if (_resterConnecte) {
        await SessionService.enregistrer(
          locataireId: doc.id, nom: data['nom'] ?? '', telephone: data['telephone'] ?? '', appartement: data['appartement'] ?? '');
      }
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => DashboardScreen(
            locataireId: doc.id,
            nom: data['nom'] ?? '',
            telephone: data['telephone'] ?? '',
            appartement: data['appartement'] ?? '',
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur de connexion: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
      setState(() => _isLoading = false);
    }
  }

  InputDecoration _champ(String libelle, String indice, {Widget? suffixe}) => InputDecoration(
        hintText: indice,
        filled: true,
        fillColor: const Color(0xFFf7f9fc),
        suffixIcon: suffixe,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFdfe4ec), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: SG.bleu, width: 1.5),
        ),
      );

  Widget _libelle(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(t, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: SG.texte)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
              child: Container(
                height: 300,
                color: SG.bleu,
                child: Stack(
                  children: [
                    Positioned.fill(child: SgMotifs(couleur: Colors.white.withValues(alpha: 0.10))),
                    Positioned(
                      right: -110,
                      bottom: -150,
                      child: Container(
                        width: 260,
                        height: 260,
                        decoration: const BoxDecoration(shape: BoxShape.circle, color: SG.bordeaux),
                      ),
                    ),
                    const Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        SgLogo(taille: 76),
                        SizedBox(height: 14),
                        Text('SG Consulting Immo',
                            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                        SizedBox(height: 2),
                        Text('Espace locataire', style: TextStyle(color: Color(0xFFc9d8f0), fontSize: 13)),
                      ]),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(26, 32, 26, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Bon retour',
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: SG.texte, letterSpacing: -0.3)),
                  const SizedBox(height: 6),
                  const Text("Connectez-vous avec le numéro et le code remis par l'agence.",
                      style: TextStyle(fontSize: 14, color: SG.gris)),
                  const SizedBox(height: 24),
                  _libelle('Téléphone'),
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: _champ('Téléphone', '06 000 00 00'),
                  ),
                  const SizedBox(height: 18),
                  _libelle("Code d'accès"),
                  TextField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: _champ(
                      "Code d'accès",
                      '••••••',
                      suffixe: IconButton(
                        tooltip: _obscurePassword ? 'Afficher le code' : 'Masquer le code',
                        icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: SG.gris),
                        onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  CheckboxListTile(
                    value: _resterConnecte,
                    onChanged: (v) => setState(() => _resterConnecte = v ?? true),
                    title: const Text('Rester connecté', style: TextStyle(fontSize: 14)),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    activeColor: SG.bleu,
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: SG.bleu,
                        foregroundColor: Colors.white,
                        elevation: 6,
                        shadowColor: SG.bleu.withValues(alpha: 0.4),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: _isLoading
                          ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                          : const Text('Se connecter', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text("Code oublié ? Contactez l'agence.",
                      textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: SG.gris)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
