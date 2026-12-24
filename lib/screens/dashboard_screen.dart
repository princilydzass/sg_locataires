import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'factures_screen.dart';
import 'historique_screen.dart';
import 'reclamations_screen.dart';
import 'profil_screen.dart';
import 'appels_loyer_screen.dart';
import '../services/badge_service.dart';
import '../ui/sg_ui.dart';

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
      extendBody: true,
      body: _screens[_currentIndex],
      bottomNavigationBar: SgNavFlottante(
        index: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          SgNavItem(Icons.home_rounded, 'Accueil'),
          SgNavItem(Icons.receipt_long_rounded, 'Factures'),
          SgNavItem(Icons.chat_bubble_outline_rounded, 'Réclamations'),
          SgNavItem(Icons.person_outline_rounded, 'Profil'),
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
    final db = FirebaseFirestore.instance;
    return Scaffold(
      backgroundColor: SG.fond,
      body: Stack(
        children: [
          Positioned.fill(child: SgMotifs(couleur: SG.bleu.withValues(alpha: 0.07))),
          SafeArea(
            bottom: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 120),
              children: [
                // En-tête : initiales, nom, cloche
                StreamBuilder<QuerySnapshot>(
                  stream: db
                      .collection('avertissements')
                      .where('locataireId', isEqualTo: locataireId)
                      .where('statut', isEqualTo: 'Non lu')
                      .snapshots(),
                  builder: (context, avertSnap) {
                    final nbNonLus = avertSnap.data?.docs.length ?? 0;
                    if (avertSnap.hasData) BadgeService.mettreAJour(nbNonLus);
                    final avertissements = avertSnap.data?.docs ?? [];
                    return Row(children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(color: SG.bleu, borderRadius: BorderRadius.circular(14)),
                        alignment: Alignment.center,
                        child: Text(_getInitiales(nom),
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text('Bonjour,', style: TextStyle(fontSize: 13, color: SG.gris)),
                          Text(nom,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: SG.texte)),
                        ]),
                      ),
                      Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => _showAvertissements(context, avertissements),
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: Badge(
                              isLabelVisible: nbNonLus > 0,
                              label: Text('$nbNonLus'),
                              backgroundColor: SG.bordeaux,
                              child: const Icon(Icons.notifications_none_rounded, color: SG.texte, semanticLabel: 'Avertissements'),
                            ),
                          ),
                        ),
                      ),
                    ]);
                  },
                ),
                const SizedBox(height: 22),

                // Carte du loyer
                StreamBuilder<QuerySnapshot>(
                  stream: db
                      .collection('factures')
                      .where('locataireId', isEqualTo: locataireId)
                      .orderBy('dateCreation', descending: true)
                      .limit(1)
                      .snapshots(),
                  builder: (context, snapshot) {
                    final facture = (snapshot.data?.docs.isNotEmpty ?? false)
                        ? snapshot.data!.docs.first.data() as Map<String, dynamic>
                        : null;
                    final statut = (facture?['statut'] ?? '').toString();
                    final paye = statut == 'Payé';
                    return Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: SG.bleu,
                        borderRadius: BorderRadius.circular(26),
                        boxShadow: [BoxShadow(color: SG.bleu.withValues(alpha: 0.28), blurRadius: 28, offset: const Offset(0, 12))],
                      ),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Expanded(
                            child: Text(
                              facture == null ? 'Mon loyer' : 'Loyer ${facture['mois'] ?? ''}',
                              style: const TextStyle(color: Color(0xFFc9d8f0), fontSize: 13),
                            ),
                          ),
                          if (facture != null)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: paye ? SG.vert : SG.bordeaux,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(paye ? 'Payé' : (statut.isEmpty ? 'À payer' : statut),
                                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                            ),
                        ]),
                        const SizedBox(height: 14),
                        if (snapshot.connectionState == ConnectionState.waiting && facture == null)
                          const SizedBox(height: 40, child: Center(child: CircularProgressIndicator(color: Colors.white)))
                        else if (facture == null)
                          const Text('Aucune facture pour le moment', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700))
                        else ...[
                          Text.rich(TextSpan(children: [
                            TextSpan(text: _fcfa(facture['montantTotal'])),
                            const TextSpan(text: ' FCFA', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                          ]), style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                          const SizedBox(height: 4),
                          Text('Loyer ${_fcfa(facture['loyer'])} · Charges ${_fcfa(facture['charges'])}',
                              style: const TextStyle(color: Color(0xFFc9d8f0), fontSize: 13)),
                        ],
                        if (appartement.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(appartement, maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Color(0xFFc9d8f0), fontSize: 13)),
                        ],
                        const SizedBox(height: 16),
                        Row(children: [
                          Expanded(
                            child: _BoutonCarte(
                              texte: 'Mes factures',
                              plein: true,
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FacturesScreen(locataireId: locataireId))),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _BoutonCarte(
                              texte: 'Historique',
                              plein: false,
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => HistoriqueScreen(locataireId: locataireId))),
                            ),
                          ),
                        ]),
                      ]),
                    );
                  },
                ),
                const SizedBox(height: 22),

                // Raccourcis
                Row(children: [
                  Expanded(child: SgRaccourci(icone: Icons.receipt_long_rounded, libelle: 'Factures', couleur: SG.bleu,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FacturesScreen(locataireId: locataireId))))),
                  Expanded(child: SgRaccourci(icone: Icons.event_note_rounded, libelle: 'Appels', couleur: SG.bordeaux,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AppelsLoyerScreen(locataireId: locataireId))))),
                  Expanded(child: SgRaccourci(icone: Icons.chat_bubble_outline_rounded, libelle: 'Réclamer', couleur: SG.bleu,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ReclamationsScreen(locataireId: locataireId))))),
                  Expanded(child: SgRaccourci(icone: Icons.call_outlined, libelle: 'Agence', couleur: SG.bordeaux,
                      onTap: () => _showContactAgence(context))),
                ]),
                const SizedBox(height: 24),

                // Activité récente : derniers appels de loyer
                Row(children: [
                  const Expanded(child: Text('Activité récente', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: SG.texte))),
                  TextButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => HistoriqueScreen(locataireId: locataireId))),
                    child: const Text('Tout voir', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ]),
                StreamBuilder<QuerySnapshot>(
                  stream: db.collection('factures').where('locataireId', isEqualTo: locataireId).limit(20).snapshots(),
                  builder: (context, snap) {
                    final docs = (snap.data?.docs ?? []).toList()
                      ..sort((a, b) {
                        final da = (a.data() as Map<String, dynamic>)['dateCreation'];
                        final dbb = (b.data() as Map<String, dynamic>)['dateCreation'];
                        final ta = da is Timestamp ? da.millisecondsSinceEpoch : 0;
                        final tb = dbb is Timestamp ? dbb.millisecondsSinceEpoch : 0;
                        return tb.compareTo(ta);
                      });
                    final derniers = docs.take(3).toList();
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      decoration: SG.carte(),
                      child: derniers.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.symmetric(vertical: 20),
                              child: Center(child: Text('Aucune activité pour le moment', style: TextStyle(color: SG.gris))),
                            )
                          : Column(children: [
                              for (var i = 0; i < derniers.length; i++)
                                Builder(builder: (_) {
                                  final d = derniers[i].data() as Map<String, dynamic>;
                                  final paye = d['statut'] == 'Payé';
                                  final date = d['dateCreation'] is Timestamp ? _formatDate((d['dateCreation'] as Timestamp).toDate()) : '';
                                  return SgLigne(
                                    icone: paye ? Icons.check_rounded : Icons.description_outlined,
                                    couleur: paye ? SG.vert : SG.bleu,
                                    fondIcone: paye ? SG.vertClair : SG.bleuClair,
                                    titre: paye ? 'Loyer ${d['mois'] ?? ''} payé' : 'Facture ${d['mois'] ?? ''}',
                                    sousTitre: date,
                                    separateur: i < derniers.length - 1,
                                    fin: Text(_fcfa(d['montantTotal']),
                                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: SG.texte)),
                                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FacturesScreen(locataireId: locataireId))),
                                  );
                                }),
                            ]),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _fcfa(dynamic v) {
    final n = (v is num) ? v.round() : (num.tryParse('$v') ?? 0).round();
    return n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ' ');
  }
}

class _BoutonCarte extends StatelessWidget {
  final String texte;
  final bool plein;
  final VoidCallback onTap;
  const _BoutonCarte({required this.texte, required this.plein, required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
        color: plein ? Colors.white : Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 13),
            child: Text(texte,
                textAlign: TextAlign.center,
                style: TextStyle(color: plein ? SG.bleu : Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
          ),
        ),
      );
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
