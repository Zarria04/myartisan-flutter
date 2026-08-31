import 'package:flutter/material.dart';
import '../services/api_services.dart';
import '../services/auth_storage.dart';

Future<void> showAvisDialog(
  BuildContext context,
  int demandeId, {
  VoidCallback? onSuccess,
}) async {
  int selectedNote = 5;
  final commentaireController = TextEditingController();

  await showDialog(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (dialogContext, setStateDialog) {
          return AlertDialog(
            title: const Text('Laisser un avis'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Note :'),
                Row(
                  children: List.generate(5, (index) {
                    final starValue = index + 1;
                    return IconButton(
                      icon: Icon(
                        starValue <= selectedNote ? Icons.star : Icons.star_border,
                        color: Colors.amber,
                      ),
                      onPressed: () {
                        setStateDialog(() => selectedNote = starValue);
                      },
                    );
                  }),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: commentaireController,
                  decoration: const InputDecoration(
                    labelText: 'Commentaire (optionnel)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Annuler'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final token = await AuthStorage.getToken();
                  if (token == null) return;

                  final result = await ApiService.createAvis(
                    token: token,
                    demandeId: demandeId,
                    note: selectedNote,
                    commentaire: commentaireController.text.isEmpty
                        ? null
                        : commentaireController.text,
                  );

                  if (!dialogContext.mounted) return;
                  Navigator.pop(dialogContext);

                  final message = result['data']['message']?.toString() ??
                      (result['success'] == true
                          ? 'Merci pour votre avis !'
                          : 'Erreur lors de l\'envoi de l\'avis');

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(message)),
                  );

                  if (result['success'] == true) {
                    onSuccess?.call();
                  }
                },
                child: const Text('Envoyer'),
              ),
            ],
          );
        },
      );
    },
  );
}