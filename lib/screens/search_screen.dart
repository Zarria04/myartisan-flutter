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
      body: Padding(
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
            ElevatedButton(
              onPressed: _isLoading ? null : _search,
              child: const Text('Rechercher'),
            ),
            const SizedBox(height: 16),
            if (_isLoading) const CircularProgressIndicator(),
            if (_errorMessage != null)
              Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
            Expanded(
              child: ListView.builder(
                itemCount: _artisans.length,
                itemBuilder: (context, index) {
                  final artisan = _artisans[index];
                  final user = artisan['user'] ?? {};
                  final missionsDeclarees = artisan['compteur_missions_declarees'] ?? 0;
                  final missionsConfirmees = artisan['compteur_missions_confirmees'] ?? 0;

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
                            Row(
                              children: [
                                const Icon(Icons.build, size: 16, color: Colors.orange),
                                const SizedBox(width: 4),
                                Text('$missionsDeclarees déclarées',
                                    style: const TextStyle(fontSize: 12, color: Colors.orange)),
                                const SizedBox(width: 16),
                                const Icon(Icons.verified, size: 16, color: Colors.green),
                                const SizedBox(width: 4),
                                Text('$missionsConfirmees confirmées',
                                    style: const TextStyle(fontSize: 12, color: Colors.green)),
                              ],
                            ),
                          ],
                        ),
                      ),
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
}