Voici les prompts IA utilisés jusqu'à maintenant. Je les ai principalement réalisés avec Copilot de VS Code, car il avait accès aux projets. Cela a notamment permis de simplifier les choses pour la connexion avec Supabase.

## Pour Supabase :

- J'ai créé la base de données. Je voulais simplement tester si tout fonctionnait correctement, donc j'ai demandé cela :

j'ai mis une supa base dans mon code et j'aimerais tester si tout fonctionne bien comment on fais ?

- Je n'avais pas encore créé de table. J'ai donc fait une nouvelle demande après avoir créé celle-ci :

ok j'ai créer une table dans ma bdd peut-tu l'utiliser pour fabriquer des cartes

- Il y avait un problème d'accès à la base de données. Je lui ai donc envoyé le message d'erreur pour savoir si le problème venait de son code ou d'une mauvaise configuration de la base de données :

PostgrestException(message: permission denied for table Card, code: 42501, details: Unauthorized, hint: Grant the required privileges to the current role with: GRANT SELECT ON public."Card" TO anon;)

- Il ne trouvait toujours pas les cartes dans la base de données, alors que j'avais normalement tout configuré correctement. Je lui ai donc demandé :

ok c'est bon mais maintenant il me dis que j'ai rien dans ma table Card alors que j'ai des trucs

- Ensuite, la page de test de la base de données qu'il avait créée a fonctionné. J'ai donc arrêté de modifier Supabase et retiré la page de test du projet. Je ne l'ai cependant pas complètement supprimée, au cas où nous rencontrerions à nouveau des problèmes lors de l'utilisation de la base de données.

## Pour le projet :

- J'avais trouvé une solution pour mettre l'application en plein écran et cela fonctionnait correctement. Cependant, après avoir fait un push pour Elias, cela ne fonctionnait plus sur son navigateur alors que tout marchait de mon côté. J'ai donc demandé comment cela était possible :

j'ai rajouter de quoi mettre en pleine écran le l'application lorsque c'est une application windows mais je le lançais aussi sur naviguateur et là sur naviguateur ça marche plus

## Prompt Elias :

[Le code et les prompts ci-dessous sont conservés sans modification.]

import 'dart:math';
import 'dart:async';
import 'dart:nativewrappers/_internal/vm/lib/ffi_patch.dart';

import 'package:flutter/material.dart';
import 'package:luminescence/Gacha/GachaPage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../Cartes/Card.dart' as game_cards;
import '../Cartes/card_data.dart';

class Pull extends State<Gachapage>{
  late Future<List<GameCardData>> _cardsFuture;
  void initState() {
    super.initState();
    _cardsFuture = _loadCards();
  }

  Future