import 'package:flutter/material.dart';
import 'package:luminescence/Cartes/Card.dart' as game_cards;
import 'package:luminescence/Cartes/card_data.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CollectionTestPage extends StatefulWidget {
  const CollectionTestPage({super.key});

  @override
  State<CollectionTestPage> createState() => _CollectionTestPageState();
}

class _CollectionTestPageState extends State<CollectionTestPage> {
  late Future<List<_OwnedCard>> _collectionFuture;

  @override
  void initState() {
    super.initState();
    _collectionFuture = _loadCollection();
  }

  Future<List<_OwnedCard>> _loadCollection() async {
    final client = Supabase.instance.client;
    final user = client.auth.currentUser;
    if (user == null) {
      throw StateError('Connecte-toi pour consulter ta collection.');
    }

    final rows = await client
        .from('Collection')
        .select(
          'quantity, card:Card(id, name, attack, life, rarity, description)',
        )
        .eq('user_id', user.id)
        .order('created_at', ascending: false);

    final cardsById = <int, _OwnedCard>{};
    for (final row in rows) {
      final cardRow = row['card'];
      if (cardRow is! Map) {
        throw const FormatException(
          'La relation entre Collection et Card est introuvable.',
        );
      }

      final card = GameCardData.fromMap(Map<String, dynamic>.from(cardRow));
      final rawQuantity = row['quantity'];
      if (rawQuantity is! num || rawQuantity < 1) {
        throw const FormatException(
          'La quantité d’une carte doit être un entier positif.',
        );
      }

      final previous = cardsById[card.id];
      cardsById[card.id] = _OwnedCard(
        card: card,
        quantity: (previous?.quantity ?? 0) + rawQuantity.toInt(),
      );
    }

    return cardsById.values.toList(growable: false);
  }

  void _reloadCollection() {
    setState(() {
      _collectionFuture = _loadCollection();
    });
  }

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
        actions: [
          IconButton(
            onPressed: _reloadCollection,
            tooltip: 'Actualiser la collection',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<_OwnedCard>>(
        future: _collectionFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Impossible de charger ta collection.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    SelectableText(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _reloadCollection,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Réessayer'),
                    ),
                  ],
                ),
              ),
            );
          }

          final cards = snapshot.data!;
          if (cards.isEmpty) {
            return const Center(
              child: Text(
                'Ta collection est vide. Tire des cartes pour la remplir.',
                textAlign: TextAlign.center,
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 300,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.68,
            ),
            itemCount: cards.length,
            itemBuilder: (context, index) {
              final item = cards[index];
              return game_cards.GameCard(
                card: item.card,
                quantity: item.quantity,
              );
            },
          );
        },
      ),
    );
  }
}

class _OwnedCard {
  const _OwnedCard({required this.card, required this.quantity});

  final GameCardData card;
  final int quantity;
}
