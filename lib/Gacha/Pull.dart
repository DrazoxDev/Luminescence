import 'dart:math';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:luminescence/Gacha/GachaPage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../Cartes/Card.dart' as game_cards;
import '../Cartes/card_data.dart';

class _PullState extends State<Gachapage>{
  late  List<GameCardData> cardsPulled = [];
  final Random randomNum = Random();
  late Future<List<GameCardData>> _cardsFuture;
  late int pulledCard;
  bool isPulling = false;

  void initState() {
    super.initState();
    _cardsFuture = _loadCards();
  }

  Future<List<GameCardData>> _loadCards() async {
  final rows = await Supabase.instance.client
      .from('Card')
      .select('name, attack, life, rarity, description')
      .order('rarity')
      .limit(50);
  return rows
      .map((row) => GameCardData.fromMap(Map<String, dynamic>.from(row)))
      .toList(growable: false);
  }

  void _reloadCards() {
    setState(() {
      cardsPulled.clear();
      _cardsFuture = _loadCards();
    });
  }


  Future<GameCardData> pullCard() async{
    List listCard = [];
    listCard = await _cardsFuture;

    if (listCard.isEmpty){
      throw new Exception("Aucune carte n'est disponible");
    }
    
    pulledCard = randomNum.nextInt(listCard.length);
    return listCard[pulledCard];
  }

  Future<List<GameCardData>> pullCards(int nbrCardsPull) async{
    List<GameCardData> cardsPulled = [];
    List listCard = [];
    GameCardData cardPulled;
    
    listCard = await _cardsFuture;

    if (listCard.isEmpty) {
      throw Exception("Aucune carte n'est disponible");
    }

    for (int i=0 ; i < nbrCardsPull ; i++){
      pulledCard = randomNum.nextInt(listCard.length);
      cardPulled = listCard[pulledCard];
      cardsPulled.add(cardPulled);
    }
    
    return cardsPulled;
  }


  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    throw UnimplementedError();
  }
}