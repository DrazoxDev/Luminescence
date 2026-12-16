import 'dart:math';

import 'package:luminescence/Cartes/card_data.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Pull {
  final Random _random = Random();
  late final Future<List<GameCardData>> _cardsFuture = _loadCards();

  Future<List<GameCardData>> _loadCards() async {
    final rows = await Supabase.instance.client
        .from('Card')
        .select('id, name, attack, life, rarity, description')
        .order('rarity')
        .limit(50);

    return rows
        .map((row) => GameCardData.fromMap(Map<String, dynamic>.from(row)))
        .toList(growable: false);
  }

  Future<List<GameCardData>> pullCards(int numberOfCards) async {
    if (numberOfCards < 1) {
      throw ArgumentError.value(
        numberOfCards,
        'numberOfCards',
        'Le nombre de cartes doit être supérieur à zéro.',
      );
    }

    final cards = await _cardsFuture;
    if (cards.isEmpty) {
      throw StateError('Aucune carte n’est disponible pour le tirage.');
    }

    return List.generate(
      numberOfCards,
      (_) => cards[_random.nextInt(cards.length)],
      growable: false,
    );
  }
}
