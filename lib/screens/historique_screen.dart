import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HistoriqueScreen extends StatelessWidget {
  final String locataireId;

  const HistoriqueScreen({super.key, required this.locataireId});

  static String _formatDate(DateTime date) {
    const mois = [
      'janvier', 'février', 'mars', 'avril', 'mai', 'juin',
      'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre',
    ];
    return '${date.day.toString().padLeft(2, '0')} ${mois[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFf1f5f9),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(child: _buildOperations()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection('locataires').doc(locataireId).get(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data() as Map<String, dynamic>? ?? {};
        final nom = data['nom'] ?? '';
        final appartement = data['appartement'] ?? '';
        final loyer = data['loyer'] ?? 0;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0c428b), Color(0xFF1a6fd4)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.history, color: Colors.white, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Historique des opérations',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              if (nom.isNotEmpty) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _HeaderChip(icon: Icons.person, label: nom)),
                    const SizedBox(width: 8),
                    Expanded(child: _HeaderChip(icon: Icons.apartment, label: appartement)),
                    const SizedBox(width: 8),
                    Expanded(child: _HeaderChip(icon: Icons.payments, label: '$loyer FCFA')),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildOperations() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('operationsClients')
          .where('locataireId', isEqualTo: locataireId)
          .orderBy('date', descending: false)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF0c428b)));
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.history_toggle_off, size: 64, color: Colors.grey),
                SizedBox(height: 12),
                Text('Aucune opération disponible', style: TextStyle(color: Colors.grey, fontSize: 15)),
              ],
            ),
          );
        }

        final docs = snapshot.data!.docs;

        // Calcul du solde cumulatif et des totaux
        double soldeCourant = 0;
        double totalDebits = 0;
        double totalCredits = 0;

        final rows = docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final montant = (data['montant'] ?? 0).toDouble();
          final type = data['typeMouvement'] ?? '';

          if (type == 'Débit') {
            soldeCourant += montant;
            totalDebits += montant;
          } else if (type == 'Crédit') {
            soldeCourant -= montant;
            totalCredits += montant;
          }

          return _OperationCard(data: data, soldeCumulatif: soldeCourant);
        }).toList();

        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                itemCount: rows.length,
                itemBuilder: (_, i) => rows[i],
              ),
            ),
            _TotalsBar(
              totalDebits: totalDebits,
              totalCredits: totalCredits,
              solde: soldeCourant,
            ),
          ],
        );
      },
    );
  }
}

// ─── Widgets internes ────────────────────────────────────────────────────────

class _HeaderChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _HeaderChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white70, size: 14),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _OperationCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final double soldeCumulatif;

  const _OperationCard({required this.data, required this.soldeCumulatif});

  @override
  Widget build(BuildContext context) {
    final type = data['typeMouvement'] ?? '';
    final montant = (data['montant'] ?? 0).toDouble();
    final libelle = data['libelle'] ?? data['description'] ?? 'Opération';
    final isDebit = type == 'Débit';

    final ts = data['date'];
    final date = ts is Timestamp ? ts.toDate() : DateTime.now();

    final montantColor = isDebit ? const Color(0xFFdc2626) : const Color(0xFF16a34a);
    final montantSign = isDebit ? '+' : '-';
    final typeIcon = isDebit ? Icons.arrow_upward : Icons.arrow_downward;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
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
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: montantColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(typeIcon, color: montantColor, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  libelle,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF1e293b)),
                ),
                const SizedBox(height: 3),
                Text(
                  HistoriqueScreen._formatDate(date),
                  style: const TextStyle(color: Colors.grey, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$montantSign${montant.toStringAsFixed(0)} FCFA',
                style: TextStyle(color: montantColor, fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 3),
              Text(
                'Solde: ${soldeCumulatif.toStringAsFixed(0)} FCFA',
                style: TextStyle(
                  color: soldeCumulatif > 0 ? const Color(0xFFdc2626) : const Color(0xFF16a34a),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TotalsBar extends StatelessWidget {
  final double totalDebits;
  final double totalCredits;
  final double solde;

  const _TotalsBar({
    required this.totalDebits,
    required this.totalCredits,
    required this.solde,
  });

  @override
  Widget build(BuildContext context) {
    final soldeColor = solde > 0 ? const Color(0xFFdc2626) : const Color(0xFF16a34a);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 10, offset: const Offset(0, -4)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _TotalChip(
              label: 'Total débits',
              value: '${totalDebits.toStringAsFixed(0)} FCFA',
              color: const Color(0xFFdc2626),
              bg: const Color(0xFFfee2e2),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _TotalChip(
              label: 'Total crédits',
              value: '${totalCredits.toStringAsFixed(0)} FCFA',
              color: const Color(0xFF16a34a),
              bg: const Color(0xFFdcfce7),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _TotalChip(
              label: 'Solde final',
              value: '${solde.toStringAsFixed(0)} FCFA',
              color: soldeColor,
              bg: soldeColor.withValues(alpha: 0.1),
            ),
          ),
        ],
      ),
    );
  }
}

class _TotalChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final Color bg;

  const _TotalChip({required this.label, required this.value, required this.color, required this.bg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
      child: Column(
        children: [
          Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
