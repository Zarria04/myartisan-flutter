import 'package:flutter/material.dart';
import '../services/api_services.dart';
import '../services/auth_storage.dart';
import '../widgets/main_app_bar.dart';
import '../widgets/avis_dialog.dart';

class DemandesRecuesScreen extends StatefulWidget {
  const DemandesRecuesScreen({super.key});

  @override
  State<DemandesRecuesScreen> createState() => _DemandesRecuesScreenState();
}

class _DemandesRecuesScreenState extends State<DemandesRecuesScreen> {
  List<dynamic> _demandes = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDemandes();
  }

  Future<void> _loadDemandes() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final token = await AuthStorage.getToken();
    if (token == null) {
      setState(() {
        _error = 'Session expirée, veuillez vous reconnecter.';
        _isLoading = false;
      });
      return;
    }

    final result = await ApiService.getDemandes(token: token);

    if (result['success'] == true) {
      setState(() {
        _demandes = result['data']['demandes'] ?? [];
        _isLoading = false;
      });
    } else {
      setState(() {
        _error = result['data']['message']?.toString() ?? 'Erreur lors du chargement';
        _isLoading = false;
      });
    }
  }

  Future<void> _confirmer(int demandeId) async {
    final token = await AuthStorage.getToken();
    if (token == null) return;

    final result = await ApiService.confirmerDemande(
      token: token,
      demandeId: demandeId,
    );

    if (!mounted) return;

    if (result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mission confirmée !')),
      );
      _loadDemandes();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['data']['message']?.toString() ?? 'Erreur'),
        ),
      );
    }
  }

  Widget _buildStatutBadge(String statutClient, String statutArtisan) {
    String label;
    Color color;

    if (statutClient == 'oui' && statutArtisan == 'oui') {
      label = 'Confirmée';
      color = Colors.green;
    } else if (statutArtisan == 'oui' && statutClient != 'oui') {
      label = 'En attente du client';
      color = Colors.orange;
    } else {
      label = 'En attente de vous';
      color = Colors.red;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MainAppBar(title: 'Demandes reçues'),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : _demandes.isEmpty
                  ? const Center(child: Text('Aucune demande reçue pour le moment.'))
                  : RefreshIndicator(
                      onRefresh: _loadDemandes,
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: _demandes.length,
                            itemBuilder: (context, index) {
                              final demande = _demandes[index];
                              final client = demande['client'];
                              final clientUser = client?['user'];
                              final nom = clientUser?['nom'] ?? '';
                              final prenom = clientUser?['prenom'] ?? '';
                              final telephone = clientUser?['telephone'] ?? '';
                              final canal = demande['contact_canal'] ?? '';
                              final statutClient = demande['statut_client'] ?? 'en_attente';
                              final statutArtisan = demande['statut_artisan'] ?? 'en_attente';

                              return Card(
                                margin: const EdgeInsets.only(bottom: 10),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '$prenom $nom',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold, fontSize: 16),
                                      ),
                                      const SizedBox(height: 4),
                                      Text('Contact : $canal • $telephone',
                                          style: const TextStyle(color: Colors.grey)),
                                      const SizedBox(height: 8),
                                      _buildStatutBadge(statutClient, statutArtisan),
                                      if (statutArtisan != 'oui') ...[
                                        const SizedBox(height: 8),
                                        SizedBox(
                                          width: double.infinity,
                                          child: ElevatedButton(
                                            onPressed: () => _confirmer(demande['id']),
                                            child: const Text('Confirmer la mission'),
                                          ),
                                        ),
                                      ],
                                      if (statutClient == 'oui' && statutArtisan == 'oui') ...[
                                        const SizedBox(height: 8),
                                        SizedBox(
                                          width: double.infinity,
                                          child: OutlinedButton.icon(
                                            onPressed: () => showAvisDialog(
                                              context,
                                              demande['id'],
                                              onSuccess: _loadDemandes,
                                            ),
                                            icon: const Icon(Icons.rate_review),
                                            label: const Text('Laisser un avis'),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
    );
  }
}