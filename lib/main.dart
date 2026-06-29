import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

// Punto di ingresso: Flutter parte da qui e monta il widget principale.
void main() {
  runApp(const FantaAI());
}

// Widget radice dell'app: definisce titolo, tema e schermata iniziale.
class FantaAI extends StatelessWidget {
  const FantaAI({super.key});

  @override
  Widget build(BuildContext context) {
    const footballGreen = Color(0xFF166534);
    const darkGreen = Color(0xFF0F2E1D);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fantacalcio AI',
      // Tema globale: Material 3, verde calcio e sfondo chiaro.
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: footballGreen),
        scaffoldBackgroundColor: const Color(0xFFF3F7F0),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: darkGreen,
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
