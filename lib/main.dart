import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'screens/home_screen.dart';
import 'screens/clubs_screen.dart';
import 'screens/flyers_screen.dart';
import 'screens/nominas_screen.dart';
import 'screens/player_detail_screen.dart';

void main() {
  runApp(const NortenosPokerApp());
}

class NortenosPokerApp extends StatelessWidget {
  const NortenosPokerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Listener(
      // 🔒 Bloquear mouse en web
      onPointerHover: (_) {},
      onPointerDown: (_) {},
      onPointerMove: (_) {},
      child: Shortcuts(
        shortcuts: <LogicalKeySet, Intent>{
          // Navegación con flechas
          LogicalKeySet(LogicalKeyboardKey.arrowLeft):
              const DirectionalFocusIntent(TraversalDirection.left),
          LogicalKeySet(LogicalKeyboardKey.arrowRight):
              const DirectionalFocusIntent(TraversalDirection.right),
          LogicalKeySet(LogicalKeyboardKey.arrowUp):
              const DirectionalFocusIntent(TraversalDirection.up),
          LogicalKeySet(LogicalKeyboardKey.arrowDown):
              const DirectionalFocusIntent(TraversalDirection.down),

          // WASD opcional en PC
          LogicalKeySet(LogicalKeyboardKey.keyA):
              const DirectionalFocusIntent(TraversalDirection.left),
          LogicalKeySet(LogicalKeyboardKey.keyD):
              const DirectionalFocusIntent(TraversalDirection.right),
          LogicalKeySet(LogicalKeyboardKey.keyW):
              const DirectionalFocusIntent(TraversalDirection.up),
          LogicalKeySet(LogicalKeyboardKey.keyS):
              const DirectionalFocusIntent(TraversalDirection.down),

          // 🔒 Desactivar TAB y Shift+TAB (evita que el foco “salte”)
          LogicalKeySet(LogicalKeyboardKey.tab): const DoNothingIntent(),
          LogicalKeySet(LogicalKeyboardKey.shift, LogicalKeyboardKey.tab):
              const DoNothingIntent(),
        },
        child: MaterialApp(
          title: 'Norteños Poker TV',
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark().copyWith(
            scaffoldBackgroundColor: Colors.black,
            primaryColor: Colors.white,
            textTheme: GoogleFonts.playfairDisplayTextTheme(
              Theme.of(context).textTheme.apply(
                    bodyColor: Colors.white,
                    displayColor: Colors.white,
                  ),
            ),
          ),
          initialRoute: '/',
          routes: {
            '/': (_) => const HomeScreen(),
            '/clubs': (_) => const ClubsScreen(),
            '/flyers': (_) => const FlyersScreen(),
            '/nominas': (_) => const NominasScreen(),
            '/player': (_) => const PlayerDetailScreen(),
          },
        ),
      ),
    );
  }
}
