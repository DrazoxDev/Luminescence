import 'package:flutter/material.dart';

class CollectionTestPage extends StatelessWidget {
  const CollectionTestPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Retour au menu',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Collection'),
      ),
      // Écran provisoire : le chargement des cartes sera ajouté plus tard.
      body: const Center(child: Text('La collection sera affichée ici.')),
    );
  }
}
