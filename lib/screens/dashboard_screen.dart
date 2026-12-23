import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'factures_screen.dart';
import 'historique_screen.dart';
import 'reclamations_screen.dart';
import 'profil_screen.dart';
import 'appels_loyer_screen.dart';
import '../services/badge_service.dart';

class DashboardScreen extends StatefulWidget {
  final String locataireId;
  final String nom;
  final String telephone;
  final String appartement;

  const DashboardScreen({
    super.key,
    required this.locataireId,
    required this.nom,
    required this.telephone,
    required this.appartement,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      _HomeTab(
        locataireId: widget.locataireId,
        nom: widget.nom,
        appartement: widget.appartement,
      ),
      FacturesScreen(locataireId: widget.locataireId),
      ReclamationsScreen(locataireId: widget.locataireId),
      ProfilScreen(
        locataireId: widget.locataireId,
        nom: widget.nom,
        telephone: widget.telephone,
        appartement: widget.appartement,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF0c428b),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Accueil'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Factures'),
          BottomNavigationBarItem(icon: Icon(Icons.report_problem), label: 'Réclamations'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  final String locataireId;
  final String nom;
  final String appartement;

  const _HomeTab({
    required this.locataireId,
    required this.nom,
    required this.appartement,
  });

  String _getInitiales(String nom) {
    final parts = nom.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    if (parts.isNotEmpty && parts[0].isNotEmpty) return parts[0][0].toUpperCase();
    return '?';
  }

  static String _formatDate(DateTime date) {
    const mois = [
      'jan.', 'fév.', 'mar.', 'avr.', 'mai', 'juin',
      'juil.', 'août', 'sep.', 'oct.', 'nov.', 'déc.',
    ];
    return '${date.day.toString().padLeft(2, '0')} ${mois[date.month - 1]} ${date.year}';
  }

  void _showContactAgence(BuildContext context) {
    Future<void> launch(String url) async {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) await launchUrl(uri);
    }

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              "Contacter l'agence",
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF0c428b)),
            ),
            const SizedBox(height: 16),
            _ContactButton(label: '📞 Appeler (1)', onTap: () => launch('tel:+242067095524')),
            const SizedBox(height: 10),
            _ContactButton(label: '📞 Appeler (2)', onTap: () => launch('tel:+242067095525')),
            const SizedBox(height: 10),
            _ContactButton(label: '💬 WhatsApp (1)', onTap: () => launch('https://wa.me/242067095524'), isWhatsApp: true),
            const SizedBox(height: 10),
            _ContactButton(label: '💬 WhatsApp (2)', onTap: () => launch('https://wa.me/242067095525'), isWhatsApp: true),
          ],
        ),
      ),
    );
  }

  void _showAvertissements(BuildContext context, List<QueryDocumentSnapshot> docs) {
    // Marque tous les avertissements non lus comme lus dès l'ouverture du modal
    if (docs.isNotEmpty) {
      final batch = FirebaseFirestore.instance.batch();
      for (final doc in docs) {
        batch.update(doc.reference, {'statut': 'Lu'});
      }
      batch.commit();
    }
    BadgeService.toutEffacer();

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Avertissements non lus',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0c428b)),
            ),
            const SizedBox(height: 12),
            if (docs.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: Text('Aucun avertissement', style: TextStyle(color: Colors.grey))),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 320),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: docs.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final data = docs[i].data() as Map<String, dynamic>;
                    final message = data['message'] ?? data['contenu'] ?? '';
                    final ts = data['date'] ?? data['dateCreation'];
                    final date = ts is Timestamp ? ts.toDate() : DateTime.now();

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.warning_amber_rounded, color: Color(0xFFf59e0b), size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(message, style: const TextStyle(fontSize: 13, color: Color(0xFF1e293b))),
                                const SizedBox(height: 4),
                                Text(_formatDate(date), style: const TextStyle(fontSize: 11, color: Colors.grey)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFf1f5f9),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('avertissements')
                    .where('locataireId', isEqualTo: locataireId)
                    .where('statut', isEqualTo: 'Non lu')
                    .snapshots(),
                builder: (context, avertSnap) {
                  final nbNonLus = avertSnap.data?.docs.length ?? 0;
                  if (avertSnap.hasData) BadgeService.mettreAJour(nbNonLus);
                  final avertissements = avertSnap.data?.docs ?? [];

                  return Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF0c428b), Color(0xFF1a6fd4)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor: Colors.white24,
                              child: Text(
                                _getInitiales(nom),
                                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Bonjour,', style: TextStyle(color: Colors.white70, fontSize: 13)),
                                  Text(nom, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(Icons.location_on, color: Colors.white70, size: 13),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          appartement,
                                          style: const TextStyle(color: Colors.white70, fontSize: 12),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 32),
                          ],
                        ),
                      ),
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.notifications_outlined, color: Colors.white, size: 26),
                              onPressed: () => _showAvertissements(context, avertissements),
                            ),
                            if (nbNonLus > 0)
                              Positioned(
                                top: 6,
                                right: 6,
                                child: Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                                  child: Text(
                                    '$nbNonLus',
                                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 20),

              // Loyer du mois depuis Firestore
              const Text('Loyer du mois', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1e293b))),
              const SizedBox(height: 10),

              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('factures')
                    .where('locataireId', isEqualTo: locataireId)
                    .orderBy('dateCreation', descending: true)
                    .limit(1)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 4))],
                      ),
                      child: const Center(
                        child: Text('Aucune facture disponible', style: TextStyle(color: Colors.grey)),
                      ),
                    );
                  }

                  final facture = snapshot.data!.docs.first.data() as Map<String, dynamic>;
                  final statut = facture['statut'] ?? 'En attente';
                  final montantTotal = facture['montantTotal'] ?? 0;
                  final loyer = facture['loyer'] ?? 0;
                  final charges = facture['charges'] ?? 0;
                  final mois = facture['mois'] ?? '';

                  Color statutColor = statut == 'Payé' ? const Color(0xFF16a34a) : const Color(0xFFd97706);
                  Color statutBg = statut == 'Payé' ? const Color(0xFFdcfce7) : const Color(0xFFfef3c7);

                  return Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 4))],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(mois, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(color: statutBg, borderRadius: BorderRadius.circular(20)),
                              child: Text(statut, style: TextStyle(color: statutColor, fontSize: 12, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Loyer de base', style: TextStyle(color: Colors.grey, fontSize: 13)),
                            Text('$loyer FCFA', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Charges', style: TextStyle(color: Colors.grey, fontSize: 13)),
                            Text('$charges FCFA', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          ],
                        ),
                        const Divider(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total à payer', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                            Text('$montantTotal FCFA', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF0c428b))),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 20),

              // Accès rapide
              const Text('Accès rapide', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1e293b))),
              const SizedBox(height: 10),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.4,
                children: [
                  _QuickCard(icon: Icons.receipt_long, label: 'Mes Factures', color: const Color(0xFF3b82f6), onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => FacturesScreen(locataireId: locataireId)));
                  }),
                  _QuickCard(icon: Icons.report_problem, label: 'Réclamations', color: const Color(0xFFef4444), onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => ReclamationsScreen(locataireId: locataireId)));
                  }),
                  _QuickCard(icon: Icons.picture_as_pdf, label: 'Mes appels de loyer', color: const Color(0xFF8b1a2b), onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => AppelsLoyerScreen(locataireId: locataireId)));
                  }),
                  _QuickCard(icon: Icons.history, label: 'Historique', color: const Color(0xFF10b981), onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => HistoriqueScreen(locataireId: locataireId)));
                  }),
                  _QuickCard(icon: Icons.contact_phone, label: "Contacter l'agence", color: const Color(0xFFf59e0b), onTap: () {
                    _showContactAgence(context);
                  }),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContactButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool isWhatsApp;

  const _ContactButton({required this.label, required this.onTap, this.isWhatsApp = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: isWhatsApp ? const Color(0xFF16a34a) : const Color(0xFF0c428b),
          side: BorderSide(color: isWhatsApp ? const Color(0xFF16a34a) : const Color(0xFF0c428b)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class _QuickCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickCard({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 3))],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1e293b))),
          ],
        ),
      ),
    );
  }
}