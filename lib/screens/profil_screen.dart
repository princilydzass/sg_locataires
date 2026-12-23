import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/session_service.dart';
import 'login_screen.dart';

class ProfilScreen extends StatefulWidget {
  final String locataireId;
  final String nom;
  final String telephone;
  final String appartement;

  const ProfilScreen({
    super.key,
    required this.locataireId,
    required this.nom,
    required this.telephone,
    required this.appartement,
  });

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  Map<String, dynamic>? _locataireData;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _chargerProfil();
  }

  Future<void> _chargerProfil() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('locataires')
          .doc(widget.locataireId)
          .get();
      if (doc.exists) {
        setState(() { _locataireData = doc.data(); _loading = false; });
      } else {
        setState(() => _loading = false);
      }
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  String _getInitiales(String nom) {
    final parts = nom.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    if (parts.isNotEmpty && parts[0].isNotEmpty) return parts[0][0].toUpperCase();
    return '?';
  }

  @override
  Widget build(BuildContext context) {
    final nom = _locataireData?['nom'] ?? widget.nom;
    final telephone = _locataireData?['telephone'] ?? widget.telephone;
    final appartement = _locataireData?['appartement'] ?? widget.appartement;
    final loyer = _locataireData?['loyer'];
    final codeClient = _locataireData?['codeClient'] ?? '-';

    return Scaffold(
      backgroundColor: const Color(0xFFf1f5f9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0c428b),
        title: const Text('Mon Profil', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        automaticallyImplyLeading: false,
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF0c428b)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Avatar
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 3))],
                    ),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: const Color(0xFF0c428b),
                          child: Text(
                            _getInitiales(nom),
                            style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(nom, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1e293b))),
                        const SizedBox(height: 4),
                        const Text('Locataire', style: TextStyle(color: Colors.grey, fontSize: 13)),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFdbeafe),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Code : $codeClient',
                            style: const TextStyle(color: Color(0xFF0c428b), fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Infos personnelles
                  _buildSection(
                    title: 'Informations personnelles',
                    items: [
                      _InfoRow(icon: Icons.phone, label: 'Téléphone', value: telephone),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Infos contrat
                  _buildSection(
                    title: 'Mon contrat',
                    items: [
                      _InfoRow(icon: Icons.apartment, label: 'Appartement', value: appartement),
                      if (loyer != null)
                        _InfoRow(
                          icon: Icons.payments,
                          label: 'Loyer mensuel',
                          value: '${(loyer as num).toStringAsFixed(0)} FCFA',
                        ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Actions
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 3))],
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.lock_outline, color: Color(0xFF0c428b)),
                          title: const Text('Changer le mot de passe', style: TextStyle(fontWeight: FontWeight.w600)),
                          trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                          onTap: () => _showChangerMdp(context),
                        ),
                        const Divider(height: 1, indent: 16, endIndent: 16),
                        ListTile(
                          leading: const Icon(Icons.logout, color: Color(0xFFdc2626)),
                          title: const Text('Se déconnecter', style: TextStyle(color: Color(0xFFdc2626), fontWeight: FontWeight.w600)),
                          onTap: () => _confirmerDeconnexion(context),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                  const Text('SG Consulting Immo — v1.0.0', style: TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
    );
  }

  Widget _buildSection({required String title, required List<_InfoRow> items}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.grey)),
          ),
          ...items.asMap().entries.map((entry) => Column(
            children: [
              ListTile(
                leading: Icon(entry.value.icon, color: const Color(0xFF0c428b), size: 22),
                title: Text(entry.value.label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                subtitle: Text(entry.value.value, style: const TextStyle(color: Color(0xFF1e293b), fontWeight: FontWeight.w600, fontSize: 14)),
              ),
              if (entry.key < items.length - 1) const Divider(height: 1, indent: 16, endIndent: 16),
            ],
          )),
        ],
      ),
    );
  }

  void _showChangerMdp(BuildContext context) {
    final ancienCtrl = TextEditingController();
    final nouveauCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => StatefulBuilder(
        builder: (context, setModalState) {
          bool isLoading = false;
          return Padding(
            padding: EdgeInsets.only(left: 24, right: 24, top: 24, bottom: MediaQuery.of(context).viewInsets.bottom + 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Changer le mot de passe', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF0c428b))),
                const SizedBox(height: 20),
                _PasswordField(controller: ancienCtrl, label: 'Ancien mot de passe'),
                const SizedBox(height: 12),
                _PasswordField(controller: nouveauCtrl, label: 'Nouveau mot de passe'),
                const SizedBox(height: 12),
                _PasswordField(controller: confirmCtrl, label: 'Confirmer le nouveau mot de passe'),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : () async {
                      final ancien = ancienCtrl.text.trim();
                      final nouveau = nouveauCtrl.text.trim();
                      final confirm = confirmCtrl.text.trim();

                      if (ancien.isEmpty || nouveau.isEmpty || confirm.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Remplissez tous les champs'), backgroundColor: Colors.red));
                        return;
                      }
                      if (nouveau != confirm) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Les mots de passe ne correspondent pas'), backgroundColor: Colors.red));
                        return;
                      }
                      if (nouveau.length < 5) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Minimum 5 caractères'), backgroundColor: Colors.red));
                        return;
                      }

                      setModalState(() => isLoading = true);

                      try {
                        final doc = await FirebaseFirestore.instance.collection('locataires').doc(widget.locataireId).get();
                        final mdpActuel = doc.data()?['motDePasse'] ?? '';

                        if (mdpActuel != ancien) {
                          setModalState(() => isLoading = false);
                          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ancien mot de passe incorrect'), backgroundColor: Colors.red));
                          return;
                        }

                        await FirebaseFirestore.instance.collection('locataires').doc(widget.locataireId).update({'motDePasse': nouveau});
                        try { await FirebaseAuth.instance.currentUser?.updatePassword('$nouveau#SG'); } catch (_) {}

                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Mot de passe modifié !'), backgroundColor: Colors.green));
                        }
                      } catch (e) {
                        setModalState(() => isLoading = false);
                        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur : $e'), backgroundColor: Colors.red));
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0c428b),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Confirmer', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _confirmerDeconnexion(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text('Voulez-vous vraiment vous déconnecter ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              FirebaseAuth.instance.signOut();
              SessionService.effacer();
              Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false);
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFdc2626), foregroundColor: Colors.white),
            child: const Text('Déconnecter'),
          ),
        ],
      ),
    );
  }
}

class _InfoRow {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow({required this.icon, required this.label, required this.value});
}

class _PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  const _PasswordField({required this.controller, required this.label});

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      obscureText: _obscure,
      decoration: InputDecoration(
        labelText: widget.label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF0c428b), width: 2)),
        suffixIcon: IconButton(
          icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
          onPressed: () => setState(() => _obscure = !_obscure),
        ),
      ),
    );
  }
}