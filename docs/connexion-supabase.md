# Connexion et inscription avec Supabase

## Ce qui a été ajouté

- `AuthPage` propose l'inscription par e-mail/mot de passe et la connexion d'un compte existant.
- `_AuthGate` écoute `onAuthStateChange`. Sans session, il montre la page de connexion ; avec une session, il ouvre le menu existant.
- Le bouton de déconnexion du menu appelle `auth.signOut()`. Le changement de session renvoie alors automatiquement à la page de connexion.
- `Supabase.initialize` est exécuté avant `runApp`. Le client `supabase_flutter` restaure la session enregistrée par défaut : après fermeture et réouverture, l'utilisateur retrouve le menu tant que sa session est valide et qu'il ne s'est pas déconnecté.

## Comment le code fonctionne

1. `main()` initialise Flutter, puis Supabase, avant de créer l'interface. Cette étape permet à Supabase de restaurer la session avant le premier affichage.
2. `_AuthGate`, dans `lib/main.dart`, écoute le flux `onAuthStateChange`. Il montre un indicateur pendant la vérification initiale, `AuthPage` sans session, ou `HomePage` avec une session.
3. `AuthPage`, dans `lib/User/AuthPage.dart`, valide les champs et appelle `signUp()` pour créer un compte ou `signInWithPassword()` pour se connecter. Les erreurs Supabase sont affichées sur la page. La confirmation d'adresse peut retarder l'ouverture de session.
4. Le bouton de déconnexion du menu appelle `signOut()`. Le flux Auth signale ensuite l'absence de session et `_AuthGate` revient à la page de connexion.

## Première inscription

1. Dans Supabase Dashboard, vérifie que le fournisseur **Email** est activé dans les paramètres d'authentification.
2. Lance l'application et choisis **Première visite ? Créer un compte**.
3. Saisis une adresse e-mail et un mot de passe d'au moins six caractères.
4. Si la confirmation d'adresse e-mail est activée dans Supabase, ouvre le message de confirmation. L'inscription peut alors créer le compte sans ouvrir immédiatement une session. Reviens ensuite dans l'application et connecte-toi.
5. Si la confirmation est désactivée, Supabase peut ouvrir la session dès la création du compte et afficher directement le menu.

Pour les liens de confirmation, vérifie l'URL de site dans **Authentication > URL Configuration**. En développement Web, elle doit correspondre à l'adresse depuis laquelle l'application est ouverte. Cette première version ne configure pas de retour par deep link pour l'application Windows ; après confirmation dans le navigateur, connecte-toi dans l'application si nécessaire.

## Connexions suivantes

Au démarrage, l'application attend l'événement initial de Supabase Auth. Si Supabase restaure une session, le menu s'affiche sans ressaisir le mot de passe. Sinon, la page de connexion est affichée. Le bouton de déconnexion efface la session et ramène à cette page.

## Enregistrer les cartes et consulter la collection

- Avant un tirage, `Pull` charge les cartes et leur identifiant `Card.id`.
- Après le tirage, `GachaPage` regroupe les copies par identifiant et appelle la fonction SQL `add_cards_to_collection`. L'opération augmente la quantité sans perdre les copies déjà obtenues.
- La page Collection lit les lignes appartenant à `auth.currentUser.id`, joint les données de `Card`, puis affiche une carte avec son nombre de copies.
- La base vérifie aussi le propriétaire avec RLS ; le filtre Flutter seul ne protège pas les données.

### Configuration obligatoire dans Supabase

Le dépôt contient le script [collection_setup.sql](./collection_setup.sql). Exécute-le une seule fois dans **Supabase Dashboard > SQL Editor**. Il ajoute `user_id` à la table existante `Collection`, définit les politiques RLS par propriétaire et crée la fonction d'ajout atomique. Il remplace les anciennes policies de `Collection` afin qu'une règle permissive existante ne rende pas les collections publiques.

Le script tente de rattacher les anciennes lignes au joueur via `Player.collection_id`. Les lignes qui n'ont pas de propriétaire correspondant restent sans propriétaire et ne seront pas visibles. Le code de l'application utilise désormais `Collection.user_id`; l'ancienne colonne `Player.collection_id` n'est pas utilisée pour les nouveaux tirages.

Après l'exécution, connecte-toi, tire une carte, puis ouvre **Collection**. En cas d'échec, l'application affiche l'erreur Supabase. Si tu as déjà des policies personnalisées qui doivent être conservées, examine-les avant d'exécuter le script : il remplace les policies de `Collection`.

## Références

- [Supabase Flutter : inscription](https://supabase.com/docs/reference/dart/auth-signup)
- [Supabase Flutter : connexion par mot de passe](https://supabase.com/docs/reference/dart/auth-signinwithpassword)
- [Supabase Flutter : écoute des changements Auth](https://supabase.com/docs/reference/dart/auth-onauthstatechange)
