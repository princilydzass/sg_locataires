import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/session_service.dart';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0c428b),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 2,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset('assets/images/app_icon.jpg', width: 100, height: 100, fit: BoxFit.contain),
                  const SizedBox(height: 12),
                  const Text(
                    'SG Consulting Immo',
                    style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Text('Espace Locataire', style: TextStyle(color: Colors.white70, fontSize: 14)),
                ],
              ),
            ),
            Expanded(
              flex: 3,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Connexion', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0c428b))),
                    const SizedBox(height: 6),
                    const Text('Entrez vos identifiants fournis par l\'agence', style: TextStyle(color: Colors.grey, fontSize: 13)),
                    const SizedBox(height: 28),
                    TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: 'Numéro de téléphone',
                        prefixIcon: const Icon(Icons.phone, color: Color(0xFF0c428b)),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFF0c428b), width: 2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        labelText: 'Mot de passe',
                        prefixIcon: const Icon(Icons.lock, color: Color(0xFF0c428b)),
                        suffixIcon: IconButton(
                          icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
                          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                        ),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFF0c428b), width: 2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    CheckboxListTile(
                      value: _resterConnecte,
                      onChanged: (v) => setState(() => _resterConnecte = v ?? true),
                      title: const Text('Rester connecté', style: TextStyle(fontSize: 14)),
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      activeColor: const Color(0xFF0c428b),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0c428b),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text('Se connecter', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}