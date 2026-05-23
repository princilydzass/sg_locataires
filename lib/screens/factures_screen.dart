import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FacturesScreen extends StatelessWidget {
  final String locataireId;

  const FacturesScreen({super.key, required this.locataireId});

  Color _statutColor(String statut) {
    switch (statut) {
      case 'Payé': return const Color(0xFF16a34a);
      case 'En attente': return const Color(0xFFd97706);
      case 'En retard': return const Color(0xFFdc2626);
      default: return Colors.grey;
    }
  }

  Color _statutBg(String statut) {
    switch (statut) {
      case 'Payé': return const Color(0xFFdcfce7);
      case 'En attente': return const Color(0xFFfef3c7);
      case 'En retard': return const Color(0xFFfee2e2);
      default: return Colors.grey.shade100;
    }
  }

  void _showDetail(BuildContext context, Map<String, dynamic> facture) {
    final montantTotal = facture['montantTotal'] ?? 0;
    final loyer = facture['loyer'] ?? 0;
    final charges = facture['charges'] ?? 0;
    final statut = facture['statut'] ?? 'En attente';

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Facture — ${facture['mois']}',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF0c428b))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(color: _statutBg(statut), borderRadius: BorderRadius.circular(20)),
                  child: Text(statut, style: TextStyle(color: _statutColor(statut), fontWeight: FontWeight.bold, fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Loyer de base', style: TextStyle(color: Colors.grey, fontSize: 14)),
                Text('${loyer.toStringAsFixed(0)} FCFA', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              ],
            ),
            const SizedBox(height: 10),
            if (charges > 0) Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Charges', style: TextStyle(color: Colors.grey, fontSize: 14)),
                Text('${charges.toStringAsFixed(0)} FCFA', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              ],
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text('${montantTotal.toStringAsFixed(0)} FCFA',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF0c428b))),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFf1f5f9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0c428b),
        title: const Text('Mes Factures', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        automaticallyImplyLeading: false,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('factures')
            .where('locataireId', isEqualTo: locataireId)
            .orderBy('dateCreation', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF0c428b)));
          }

          if (snapshot.hasError) {
            return Center(child: Text('Erreur : ${snapshot.error}', style: const TextStyle(color: Colors.red)));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long_outlined, size: 60, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('Aucune facture disponible', style: TextStyle(color: Colors.grey, fontSize: 15)),
                ],
              ),
            );
          }

          final factures = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: factures.length,
            itemBuilder: (context, index) {
              final data = factures[index].data() as Map<String, dynamic>;
              final statut = data['statut'] ?? 'En attente';
              final montantTotal = data['montantTotal'] ?? 0;
              final mois = data['mois'] ?? '-';

              // Date formatée
              String dateStr = '-';
              if (data['dateCreation'] != null) {
                final ts = data['dateCreation'] as Timestamp;
                final dt = ts.toDate();
                dateStr = '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
              }

              return GestureDetector(
                onTap: () => _showDetail(context, data),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 3)),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: const Color(0xFFe8f0fb), borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.receipt_long, color: Color(0xFF0c428b), size: 26),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(mois, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1e293b))),
                            const SizedBox(height: 4),
                            Text('Créée le $dateStr', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${(montantTotal as num).toStringAsFixed(0)} FCFA',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0c428b)),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(color: _statutBg(statut), borderRadius: BorderRadius.circular(20)),
                            child: Text(statut,
                                style: TextStyle(color: _statutColor(statut), fontSize: 11, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}