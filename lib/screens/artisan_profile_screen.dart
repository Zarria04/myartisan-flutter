import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/api_services.dart';
import '../services/auth_storage.dart';
import '../widgets/main_app_bar.dart';

class ArtisanProfileScreen extends StatefulWidget {
  final int artisanId;

  const ArtisanProfileScreen({super.key, required this.artisanId});

  @override
  State<ArtisanProfileScreen> createState() => _ArtisanProfileScreenState();
}

class _ArtisanProfileScreenState extends State<ArtisanProfileScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _artisan;
  List<dynamic> _avis = [];
  double? _noteMoyenne;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  void _loadProfile() async {
    final token = await AuthStorage.getToken();
    if (token == null) return;

    final result = await ApiService.getArtisanProfile(
      token: token,
      artisanId: widget.artisanId,
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      if (result['success'] == true) {
        _artisan = result['data']['artisan'];
        _avis = result['data']['avis'] ?? [];
        _noteMoyenne = (result['data']['note_moyenne'] as num?)?.toDouble();
      }
    });
  }

  void _contacter(String canal) async {
    final token = await AuthStorage.getToken();
    if (token == null || !mounted) return;

    // On enregistre la demande côté back-end
    await ApiService.createDemande(
      token: token,
      artisanId: widget.artisanId,
      contactCanal: canal,
    );

    final telephone = _artisan?['user']?['telephone'] ?? '';
    final email = _artisan?['user']?['email'] ?? '';

    Uri? uri;
    if (canal == 'whatsapp') {
      final numero = telephone.replaceAll(RegExp(r'[^0-9]'), '');
      uri = Uri.parse('https://wa.me/$numero');
    } else if (canal == 'email') {
      uri = Uri.parse('mailto:$email');
    } else if (canal == 'appel') {
      uri = Uri.parse('tel:$telephone');
    }

    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible d\'ouvrir cette application')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_artisan == null) {
      return const Scaffold(body: Center(child: Text('Artisan introuvable')));
    }

    final user = _artisan!['user'] ?? {};

    return Scaffold(
      appBar: MainAppBar(title: '${user['prenom'] ?? ''} ${user['nom'] ?? ''}'),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Text(
              _artisan!['secteur_activite'] ?? '',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text(_artisan!['ville'] ?? ''),
            const SizedBox(height: 8),
            if (_noteMoyenne != null)
              Text('Note moyenne : $_noteMoyenne / 5 (${_avis.length} avis)'),
            const SizedBox(height: 20),

            // Boutons de contact
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _contacter('whatsapp'),
                  icon: const Icon(Icons.chat),
                  label: const Text('WhatsApp'),
                ),
                ElevatedButton.icon(
                  onPressed: () => _contacter('email'),
                  icon: const Icon(Icons.email),
                  label: const Text('Email'),
                ),
                ElevatedButton.icon(
                  onPressed: () => _contacter('appel'),
                  icon: const Icon(Icons.phone),
                  label: const Text('Appel'),
                ),
              ],
            ),
            const SizedBox(height: 24),

                        const Text('Avis', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (_avis.isEmpty) const Text('Aucun avis pour le moment.'),
            ..._avis.map((a) {
              final clientUser = a['demande']?['client']?['user'];
              final nomClient = clientUser != null
                  ? '${clientUser['prenom'] ?? ''} ${clientUser['nom'] ?? ''}'
                  : 'Client';
              return Card(
                child: ListTile(
                  title: Row(
                    children: [
                      ...List.generate(5, (i) {
                        return Icon(
                          i < (a['note'] ?? 0) ? Icons.star : Icons.star_border,
                          color: Colors.amber,
                          size: 18,
                        );
                      }),
                      const SizedBox(width: 8),
                      Text(nomClient,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  subtitle: a['commentaire'] != null && a['commentaire'] != ''
                      ? Text(a['commentaire'])
                      : null,
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}