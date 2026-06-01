import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReclamationsScreen extends StatefulWidget {
  final String locataireId;

  const ReclamationsScreen({super.key, required this.locataireId});

  @override
  State<ReclamationsScreen> createState() => _ReclamationsScreenState();
}

class _ReclamationsScreenState extends State<ReclamationsScreen> {
  static String _formatDate(DateTime date) {
    const mois = [
      'jan.', 'fév.', 'mar.', 'avr.', 'mai', 'juin',
      'juil.', 'août', 'sep.', 'oct.', 'nov.', 'déc.',
    ];
    return '${date.day.toString().padLeft(2, '0')} ${mois[date.month - 1]} ${date.year}';
  }

  Color _statutColor(String s) {
    switch (s) {
      case 'Résolu': return const Color(0xFF16a34a);
      case 'En cours': return const Color(0xFFd97706);
      case 'Rejeté': return const Color(0xFFdc2626);
      default: return Colors.grey;
    }
  }

  Color _statutBg(String s) {
    switch (s) {
      case 'Résolu': return const Color(0xFFdcfce7);
      case 'En cours': return const Color(0xFFfef3c7);
      case 'Rejeté': return const Color(0xFFfee2e2);
      default: return Colors.grey.shade100;
    }
  }

  Color _urgenceColor(String u) => u == 'Urgent' ? const Color(0xFFdc2626) : const Color(0xFF3b82f6);
  Color _urgenceBg(String u) => u == 'Urgent' ? const Color(0xFFfee2e2) : const Color(0xFFdbeafe);

  void _showNouvelleReclamation() {
    final objetController = TextEditingController();
    final descController = TextEditingController();
    String urgence = 'Normal';
    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 24, right: 24, top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Nouvelle réclamation',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0c428b)),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: objetController,
                decoration: InputDecoration(
                  labelText: 'Objet',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF0c428b), width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: descController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF0c428b), width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text('Niveau d\'urgence', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 8),
              Row(
                children: ['Normal', 'Urgent'].map((u) => GestureDetector(
                  onTap: () => setModalState(() => urgence = u),
                  child: Container(
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    decoration: BoxDecoration(
                      color: urgence == u ? _urgenceBg(u) : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: urgence == u ? _urgenceColor(u) : Colors.transparent),
                    ),
                    child: Text(
                      u,
                      style: TextStyle(
                        color: urgence == u ? _urgenceColor(u) : Colors.grey,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                )).toList(),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isSubmitting ? null : () async {
                    if (objetController.text.isEmpty || descController.text.isEmpty) return;
                    setModalState(() => isSubmitting = true);
                    try {
                      await FirebaseFirestore.instance.collection('reclamations').add({
                        'locataireId': widget.locataireId,
                        'objet': objetController.text.trim(),
                        'description': descController.text.trim(),
                        'urgence': urgence,
                        'statut': 'En cours',
                        'dateCreation': Timestamp.now(),
                      });
                      if (context.mounted) Navigator.pop(context);
                    } catch (_) {
                      setModalState(() => isSubmitting = false);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0c428b),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: isSubmitting
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Soumettre', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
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
        title: const Text('Mes Réclamations', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        automaticallyImplyLeading: false,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showNouvelleReclamation,
        backgroundColor: const Color(0xFF0c428b),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Nouvelle', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('reclamations')
            .where('locataireId', isEqualTo: widget.locataireId)
            .orderBy('dateCreation', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF0c428b)));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('Aucune réclamation', style: TextStyle(color: Colors.grey)),
            );
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final r = docs[index].data() as Map<String, dynamic>;
              final objet = r['objet'] ?? '';
              final description = r['description'] ?? '';
              final statut = r['statut'] ?? 'En cours';
              final urgence = r['urgence'] ?? 'Normal';
              final ts = r['dateCreation'];
              final date = ts is Timestamp ? _formatDate(ts.toDate()) : '';

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 3))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(objet, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1e293b))),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(color: _statutBg(statut), borderRadius: BorderRadius.circular(20)),
                          child: Text(statut, style: TextStyle(color: _statutColor(statut), fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(description, style: const TextStyle(color: Colors.grey, fontSize: 13), maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(date, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(color: _urgenceBg(urgence), borderRadius: BorderRadius.circular(20)),
                          child: Text(urgence, style: TextStyle(color: _urgenceColor(urgence), fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
