import 'package:flutter/material.dart';
import 'package:luminescence/Cartes/Card.dart' as game_cards;
import 'package:luminescence/Cartes/card_data.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'Pull.dart';

class Gachapage extends StatefulWidget {
  const Gachapage({super.key});
  @override
  State<Gachapage> createState() => _GachapageState();
}

class _GachapageState extends State<Gachapage> {
  final Pull pull = Pull();
  List<GameCardData> cardsPulled = [];
  bool hasPulledCards = false;
  bool isPulling = false;

  Future<void> onPullCards(int number) async {
    setState(() => isPulling = true);

    try {
      final cards = await pull.pullCards(number);
      final quantities = <String, int>{};
      for (final card in cards) {
        quantities.update(
          card.id.toString(),
          (quantity) => quantity + 1,
          ifAbsent: () => 1,
        );
      }

      await Supabase.instance.client.rpc(
        'add_cards_to_collection',
        params: {'card_quantities': quantities},
      );

      if (!mounted) return;

      setState(() {
        cardsPulled = cards;
        hasPulledCards = cardsPulled.isNotEmpty;
        isPulling = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() => isPulling = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Le tirage a échoué : $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Retour au menu',
          onPressed: () {
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
        ),
        title: const Text('Invoquer'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey,
              border: Border.all(color: Colors.black, width: 2),
            ),
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                Expanded(
                  child: isPulling
                      ? const Center(child: CircularProgressIndicator())
                      : hasPulledCards
                      ? GridView.builder(
                          padding: const EdgeInsets.all(12),
                          gridDelegate:
                              const SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 300,
                                mainAxisSpacing: 16,
                                crossAxisSpacing: 16,
                                childAspectRatio: 0.68,
                              ),
                          itemCount: cardsPulled.length,
                          itemBuilder: (context, index) {
                            return game_cards.GameCard(
                              card: cardsPulled[index],
                            );
                          },
                        )
                      : Center(
                          child: Image.asset(
                            'lib/assets/images/bosster_defaut.png',
                            width: 300,
                            height: 500,
                            fit: BoxFit.contain,
                          ),
                        ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: isPulling ? null : () => onPullCards(1),
                      child: const Text('Tirer une carte'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: isPulling ? null : () => onPullCards(10),
                      child: const Text('Tirer 10 cartes'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
