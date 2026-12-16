import 'dart:math';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_layout_grid/flutter_layout_grid.dart';
import 'package:luminescence/AppStyle.dart';
import 'package:luminescence/Collections/CollectionView.dart';
import 'package:luminescence/Collections/cards_test_page.dart';
import 'package:luminescence/Combat/FightFirstPage.dart';
import 'package:luminescence/Gacha/GachaPage.dart';
import 'package:luminescence/Missions/QuestsPage.dart';
import 'package:luminescence/User/AuthPage.dart';
import 'package:luminescence/User/ProfilPage.dart';
import 'package:luminescence/User/SettingsPage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:window_manager/window_manager.dart';

// void main() {
//   runApp(const MainApp());
// }
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://hcipjhebepaaeqxordxj.supabase.co',
    publishableKey: 'sb_publishable_nqIJ_feh-ZZ-KTqXMktykQ_vaP1uY0K',
  );
  runApp(const MainApp());

  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.windows) {
    await WidgetsBinding.instance.endOfFrame;
    final window = WindowManager.instance.getCurrent();
    if (window == null) {
      throw StateError('La fenêtre Windows n’est pas encore disponible.');
    }

    window.titleBarStyle = TitleBarStyle.hidden; // enlève la barre de titre
    window.isFullScreen = true; // d'abord le plein écran
    window.isResizable = false; // puis on bloque le redimensionnement
    window.isMaximizable = false;
    window.isMinimizable = false;
    window.show();
    window.focus();
  }
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      // Define named routes
      initialRoute: '/',
      routes: {
        '/': (context) => const _AuthGate(),
        '/pagetest': (context) => const CardsTestPage(),
        '/cards': (context) => const CollectionTestPage(),
        '/profil': (context) => Profilpage(),
        '/gacha': (context) => Gachapage(),
        '/settings': (context) => Settingspage(),
        '/quests': (context) => Questspage(),
        '/fights': (context) => Fightfirstpage(),
      },
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: SelectableText(
                  'Impossible de vérifier la session Supabase : '
                  '${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }

        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return snapshot.data!.session == null
            ? const AuthPage()
            : const HomePage();
      },
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Luminescence'),
        actions: [
          IconButton(
            tooltip: 'Se déconnecter',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              try {
                await Supabase.instance.client.auth.signOut();
              } on AuthException catch (error) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(error.message)));
              } catch (error) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Déconnexion impossible : $error')),
                );
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/pagetest'),
        icon: const Icon(Icons.storage),
        label: const Text('Tester la base'),
      ),
      body: Container(
        padding: EdgeInsets.all(10),
        child: LayoutGrid(
          areas: '''
              cards   cards   cards   profil  profil
              gacha   gacha   fight   fight   fight
              gacha   gacha   fight   fight   fight
              quests  quests  quests  quests  param
            ''',
          columnSizes: [1.fr, 1.fr, 1.fr, 1.fr, 1.fr],
          rowSizes: [1.fr, 1.fr, 1.fr, 1.fr],
          columnGap: 10,
          rowGap: 10,
          children: [
            InkWell(
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Colors.green,
                ),
                child: Text('Invoquer une carte', style: Appstyle.menuTitre),
              ),
              onTap: () {
                Navigator.pushNamed(context, '/gacha');
                print("Tapped on Gacha");
              },
            ).inGridArea('gacha'),
            InkWell(
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Colors.yellow,
                ),
                child: Text(
                  'Participer à un combat',
                  style: Appstyle.menuTitre,
                ),
              ),
              onTap: () {
                Navigator.pushNamed(context, '/fights');
                print("Tapped on Fight");
              },
            ).inGridArea('fight'),

            InkWell(
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Colors.red,
                ),
                child: Text(
                  'Visionner les missions',
                  style: Appstyle.menuTitre,
                ),
              ),
              onTap: () {
                Navigator.pushNamed(context, '/quests');
                print("Tapped on Quest");
              },
            ).inGridArea('quests'),

            InkWell(
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Colors.purple,
                ),
                child: Text(
                  'Voir sa collection de carte',
                  style: Appstyle.menuTitre,
                ),
              ),
              onTap: () {
                Navigator.pushNamed(context, '/cards');
                print("Tapped on Cards");
              },
            ).inGridArea('cards'),

            InkWell(
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Colors.blue,
                ),
                child: Text('Consulter son profil', style: Appstyle.menuTitre),
              ),
              onTap: () {
                Navigator.pushNamed(context, '/profil');
                print("Tapped on Profil");
              },
            ).inGridArea('profil'),

            InkWell(
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Colors.pink,
                ),
                child: Text(
                  'Consulter ses paramètres',
                  style: Appstyle.menuTitre,
                ),
              ),
              onTap: () {
                Navigator.pushNamed(context, '/settings');
                print("Tapped on Settings");
              },
            ).inGridArea('param'),
          ],
        ),
      ),
    );
  }
}
