import 'package:flutter/material.dart';

class Gachapage extends StatelessWidget {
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
                          onPressed: () {},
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
