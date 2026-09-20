import 'package:flutter/material.dart';
import '../services/api_services.dart';
import '../services/auth_storage.dart';
import 'artisan_profile_screen.dart';
import '../widgets/main_app_bar.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _villeController = TextEditingController();
  final _secteurController = TextEditingController();

  bool _isLoading = false;
  List<dynamic> _artisans = [];
  String? _errorMessage;

  void _search() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final token = await AuthStorage.getToken();

    if (token == null) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Vous devez être connecté pour rechercher.';
      });
      return;
    }

    final result = await ApiService.searchArtisans(
      token: token,
      ville: _villeController.text,
      secteurActivite: _secteurController.text,
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      if (result['success'] == true) {
        _artisans = result['data']['artisans'] ?? [];
      } else {
        _errorMessage = 'Erreur lors de la recherche.';
      }
    });
  }

  @override
  void dispose() {
    _villeController.dispose();
    _secteurController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MainAppBar(title: 'Rechercher un artisan'),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  TextField(
                    controller: _villeController,
                    decoration: const InputDecoration(labelText: 'Ville'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _secteurController,
                    decoration: const InputDecoration(labelText: 'Secteur d\'activité'),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: 200,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: _isLoading ? null : _search,
                      child: const Text('Rechercher'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade400),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(
                      child: Text(
                        'Espace publicitaire — bientôt disponible',
                        style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_isLoading) const CircularProgressIndicator(),
                  if (_errorMessage != null)
                    Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 8),
                  ..._artisans.map((artisan) {
                    final user = artisan['user'] ?? {};
                    final missionsDeclarees = artisan['compteur_missions_declarees'] ?? 0;
                    final missionsConfirmees = artisan['compteur_missions_confirmees'] ?? 0;
                    final noteMoyenneRaw = artisan['note_moyenne'];
                    final noteMoyenne = noteMoyenneRaw != null
                        ? (noteMoyenneRaw as num).toStringAsFixed(1)
                        : null;

                    return Card(
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ArtisanProfileScreen(artisanId: artisan['id']),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${user['prenom'] ?? ''} ${user['nom'] ?? ''}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${artisan['secteur_activite'] ?? ''} - ${artisan['ville'] ?? ''}',
                                style: const TextStyle(color: Colors.black87),
                              ),
                              Text(
                                'Tél: ${user['telephone'] ?? ''}',
                                style: const TextStyle(color: Colors.grey),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 16,
                                runSpacing: 4,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.build, size: 16, color: Colors.orange),
                                      const SizedBox(width: 4),
                                      Text('$missionsDeclarees déclarées',
                                          style: const TextStyle(fontSize: 12, color: Colors.orange)),
                                    ],
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.verified, size: 16, color: Colors.green),
                                      const SizedBox(width: 4),
                                      Text('$missionsConfirmees confirmées',
                                          style: const TextStyle(fontSize: 12, color: Colors.green)),
                                    ],
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.star, size: 16, color: Colors.amber),
                                      const SizedBox(width: 4),
                                      Text(
                                        noteMoyenne != null ? '$noteMoyenne / 5' : 'Pas encore noté',
                                        style: const TextStyle(fontSize: 12, color: Colors.amber),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}