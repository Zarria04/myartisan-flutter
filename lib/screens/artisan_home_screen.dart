import 'package:flutter/material.dart';
import '../widgets/main_app_bar.dart';
import 'demandes_recues_screen.dart';

class ArtisanHomeScreen extends StatelessWidget {
  const ArtisanHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MainAppBar(title: 'MyArtisan - Artisan'),

      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: () {
                  // On créera l'écran "Demandes reçues" 
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const DemandesRecuesScreen()),
                  );
                },
                child: const Text('Demandes reçues', style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}