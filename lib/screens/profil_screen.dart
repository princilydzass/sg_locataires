import 'package:flutter/material.dart';
import 'login_screen.dart';

class ProfilScreen extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFf1f5f9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0c428b),
        title: const Text('Mon Profil', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        automaticallyImplyLeading: false,
        elevation: 0,
      ),
      body: SingleChildScrollView(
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
                    child: const Text('JD', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 12),
                  const Text('Jean Dupont', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1e293b))),
                  const SizedBox(height: 4),
                  const Text('Locataire', style: TextStyle(color: Colors.grey, fontSize: 13)),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Infos personnelles
            _Section(
              title: 'Informations personnelles',
              items: const [
                _InfoItem(icon: Icons.phone, label: 'Téléphone', value: '+242 06 XXX XX XX'),
                _InfoItem(icon: Icons.email, label: 'Email', value: 'jean.dupont@email.com'),
              ],
            ),

            const SizedBox(height: 16),

            // Infos contrat
            _Section(
              title: 'Mon contrat',
              items: const [
                _InfoItem(icon: Icons.apartment, label: 'Appartement', value: 'APP-03, Résidence Les Palmiers'),
                _InfoItem(icon: Icons.payments, label: 'Loyer mensuel', value: '80 000 FCFA'),
                _InfoItem(icon: Icons.calendar_today, label: 'Début contrat', value: '01/01/2025'),
                _InfoItem(icon: Icons.event, label: 'Fin contrat', value: '31/12/2026'),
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

  void _showChangerMdp(BuildContext context) {
    final ancienCtrl = TextEditingController();
    final nouveauCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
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
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0c428b),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Confirmer', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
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
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFdc2626), foregroundColor: Colors.white),
            child: const Text('Déconnecter'),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<_InfoItem> items;

  const _Section({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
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
          ...items.map((item) => Column(
            children: [
              ListTile(
                leading: Icon(item.icon, color: const Color(0xFF0c428b), size: 22),
                title: Text(item.label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                subtitle: Text(item.value, style: const TextStyle(color: Color(0xFF1e293b), fontWeight: FontWeight.w600, fontSize: 14)),
              ),
              if (item != items.last) const Divider(height: 1, indent: 16, endIndent: 16),
            ],
          )),
        ],
      ),
    );
  }
}

class _InfoItem {
  final IconData icon;
  final String label;
  final String value;
  const _InfoItem({required this.icon, required this.label, required this.value});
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