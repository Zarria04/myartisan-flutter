import 'package:flutter/material.dart';
import '../services/api_services.dart';
import '../widgets/dropdown_with_other.dart';

const List<String> villesMaroc = [
  'Casablanca', 'Rabat', 'Marrakech', 'Fès', 'Tanger', 'Agadir',
  'Meknès', 'Oujda', 'Kénitra', 'Tétouan', 'Salé', 'Mohammédia',
  'El Jadida', 'Béni Mellal', 'Nador', 'Safi',
];

const List<String> secteursActivite = [
  'Plomberie', 'Électricité', 'Peinture', 'Menuiserie', 'Maçonnerie',
  'Climatisation', 'Carrelage', 'Jardinage', 'Serrurerie', 'Vitrerie',
  'Plâtrerie', 'Nettoyage',
];

class RegisterArtisanScreen extends StatefulWidget {
  const RegisterArtisanScreen({super.key});

  @override
  State<RegisterArtisanScreen> createState() => _RegisterArtisanScreenState();
}

class _RegisterArtisanScreenState extends State<RegisterArtisanScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nomController = TextEditingController();
  final _prenomController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _telephoneController = TextEditingController();
  final _cinController = TextEditingController();
  String? _ville;
  String? _secteur;

  bool _isLoading = false;

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _telephoneController.dispose();
    _cinController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final result = await ApiService.registerArtisan(
        nom: _nomController.text,
        prenom: _prenomController.text,
        email: _emailController.text,
        password: _passwordController.text,
        telephone: _telephoneController.text,
        ville: _ville ?? '',
        cin: _cinController.text,
        secteurActivite: _secteur ?? '',
      );

      if (!mounted) return;

      setState(() => _isLoading = false);

      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Inscription réussie !')),
        );
      } else {
        final errors = result['data']['errors'] ?? result['data']['message'];
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : $errors')),
        );
      }
    }
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inscription Artisan')),
            body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _nomController,
                    decoration: _decoration('Nom'),
                    validator: (value) =>
                        (value == null || value.isEmpty) ? 'Champ requis' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _prenomController,
                    decoration: _decoration('Prénom'),
                    validator: (value) =>
                        (value == null || value.isEmpty) ? 'Champ requis' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _emailController,
                    decoration: _decoration('Email'),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) =>
                        (value == null || !value.contains('@')) ? 'Email invalide' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passwordController,
                    decoration: _decoration('Mot de passe'),
                    obscureText: true,
                    validator: (value) =>
                        (value == null || value.length < 6) ? 'Minimum 6 caractères' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _telephoneController,
                    decoration: _decoration('Téléphone'),
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 16),
                  DropdownWithOther(
                    label: 'Ville',
                    options: villesMaroc,
                    onChanged: (value) => _ville = value,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _cinController,
                    decoration: _decoration('CIN'),
                    validator: (value) =>
                        (value == null || value.isEmpty) ? 'Champ requis' : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownWithOther(
                    label: 'Secteur d\'activité',
                    options: secteursActivite,
                    onChanged: (value) => _secteur = value,
                  ),
                  const SizedBox(height: 28),
                  _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : SizedBox(
                          width: 260,
                          height: 60,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: _submit,
                            child: const Text('S\'inscrire'),
                          ),
                        ),
                ],
              ),
            ),
            ),
          ),
        ),
      ),
    );
  }
}