import 'package:flutter/material.dart';

class ReclamationsScreen extends StatefulWidget {
  final String locataireId;

  const ReclamationsScreen({super.key, required this.locataireId});

  @override
  State<ReclamationsScreen> createState() => _ReclamationsScreenState();
}

class _ReclamationsScreenState extends State<ReclamationsScreen> {
  final List<Map<String, dynamic>> _reclamations = [
    {
      'objet': 'Fuite d\'eau dans la salle de bain',
      'date': '10/05/2026',
      'statut': 'En cours',
      'urgence': 'Urgent',
      'description': 'Il y a une fuite sous le lavabo depuis 2 jours.',
    },
    {
      'objet': 'Panne électrique chambre',
      'date': '02/04/2026',
      'statut': 'Résolu',
      'urgence': 'Normal',
      'description': 'La prise électrique de la chambre ne fonctionne plus.',
    },
  ];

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

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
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
              const Text('Nouvelle réclamation', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0c428b))),
              const SizedBox(height: 20),
              TextField(
                controller: objetController,
                decoration: InputDecoration(
                  labelText: 'Objet',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF0c428b), width: 2)),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: descController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF0c428b), width: 2)),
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
                    child: Text(u, style: TextStyle(color: urgence == u ? _urgenceColor(u) : Colors.grey, fontWeight: FontWeight.bold, fontSize: 13)),
                  ),
                )).toList(),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    if (objetController.text.isEmpty || descController.text.isEmpty) return;
                    setState(() {
                      _reclamations.insert(0, {
                        'objet': objetController.text,
                        'date': 'Aujourd\'hui',
                        'statut': 'En cours',
                        'urgence': urgence,
                        'description': descController.text,
                      });
                    });
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0c428b),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Soumettre', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
      body: _reclamations.isEmpty
          ? const Center(child: Text('Aucune réclamation', style: TextStyle(color: Colors.grey)))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _reclamations.length,
              itemBuilder: (context, index) {
                final r = _reclamations[index];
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
                            child: Text(r['objet'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1e293b))),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(color: _statutBg(r['statut']), borderRadius: BorderRadius.circular(20)),
                            child: Text(r['statut'], style: TextStyle(color: _statutColor(r['statut']), fontSize: 11, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(r['description'], style: const TextStyle(color: Colors.grey, fontSize: 13), maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(r['date'], style: const TextStyle(color: Colors.grey, fontSize: 12)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(color: _urgenceBg(r['urgence']), borderRadius: BorderRadius.circular(20)),
                            child: Text(r['urgence'], style: TextStyle(color: _urgenceColor(r['urgence']), fontSize: 11, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}