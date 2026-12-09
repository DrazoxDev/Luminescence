import 'package:flutter/material.dart';
import 'package:luminescence/Cartes/card_data.dart';

import 'Pull.dart';

class Gachapage extends StatefulWidget {
  const Gachapage({super.key});
  @override
  State<Gachapage> createState() => _GachapageState();
}

class _GachapageState extends State<Gachapage> {
  final Pull pull = Pull();
  var cardsPull;
  List<GameCardData> cardsPulled = [];

  // Future<List<GameCardData>> onPullCards(int number) async {
  //   List<GameCardData> cards = await pull.pullCards(number);
  //   return cards;
  // }
  Future<void> onPullCards(int number) async {
    List<GameCardData> cards = await pull.pullCards(number);
    cardsPulled = cards;
    print(cardsPulled);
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
        padding: EdgeInsetsGeometry.all(100),
        child: Center(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.grey,
              border: Border.all(color: Colors.black, width: 2),
            ),
            padding: EdgeInsets.all(10),
            child: Column(
              children: [
                Image.asset(
                  'lib/assets/images/bosster_defaut.png',
                  width: 300,
                  height: 500,
                  fit: BoxFit.contain,
                ),
                Center(
                  child: Container(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton(
                          onPressed: () => onPullCards(1),
                          child: Text("Tirer une carte"),
                        ),
                        ElevatedButton(
                          onPressed: () {},
                          child: Text("Tirer 10 cartes"),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
