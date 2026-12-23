import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

/// « Mes appels de loyer » : PDF envoyés par l'agence (collection appelsLoyer)
class AppelsLoyerScreen extends StatelessWidget {
  final String locataireId;
  const AppelsLoyerScreen({super.key, required this.locataireId});

  static const _bleu = Color(0xFF0c428b);

  String _date(dynamic v) {
    DateTime? d;
    if (v is Timestamp) d = v.toDate();
    if (v is String) d = DateTime.tryParse(v);
    if (d == null) return '';
    String deux(int n) => n.toString().padLeft(2, '0');
    return '${deux(d.day)}/${deux(d.month)}/${d.year}';
  }

  String _montant(dynamic v) {
    final n = (v is num) ? v.round() : int.tryParse('$v') ?? 0;
    final s = n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ' ');
    return '$s FCFA';
  }

  Future<void> _ouvrir(BuildContext context, DocumentSnapshot doc, String url) async {
    try {
      if ((doc.data() as Map<String, dynamic>)['statut'] != 'Lu') {
        doc.reference.update({'statut': 'Lu'});
      }
    } catch (_) {}
    final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Impossible d'ouvrir le document")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFf1f5f9),
      appBar: AppBar(
        title: const Text('Mes appels de loyer'),
        backgroundColor: _bleu,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('appelsLoyer')
            .where('locataireId', isEqualTo: locataireId)
            .snapshots(),
        builder: (context, snap) {
          if (snap.hasError) {
            return const Center(child: Text('Erreur de chargement'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snap.data!.docs.toList()
            ..sort((a, b) {
              final da = (a.data() as Map<String, dynamic>)['dateCreation'];
              final db = (b.data() as Map<String, dynamic>)['dateCreation'];
              final ta = da is Timestamp ? da.millisecondsSinceEpoch : 0;
              final tb = db is Timestamp ? db.millisecondsSinceEpoch : 0;
              return tb.compareTo(ta);
            });
          if (docs.isEmpty) {
            return const Center(
              child: Text("Aucun appel de loyer pour le moment", style: TextStyle(color: Colors.grey)),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final d = docs[i].data() as Map<String, dynamic>;
              final url = (d['urlPdf'] ?? d['pdfUrl'] ?? '').toString();
              final nonLu = d['statut'] != 'Lu';
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: nonLu ? Border.all(color: _bleu, width: 1.2) : null,
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 3))],
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFfee2e2),
                    child: Icon(Icons.picture_as_pdf, color: Color(0xFFdc2626)),
                  ),
                  title: Text(
                    (d['titre'] ?? 'Appel de loyer ${d['mois'] ?? ''}').toString(),
                    style: TextStyle(fontWeight: nonLu ? FontWeight.bold : FontWeight.w600),
                  ),
                  subtitle: Text('${d['mois'] ?? ''}  •  ${_montant(d['montant'])}\nReçu le ${_date(d['dateCreation'])}'),
                  isThreeLine: true,
                  trailing: const Icon(Icons.open_in_new, color: _bleu),
                  onTap: url.isEmpty ? null : () => _ouvrir(context, docs[i], url),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
