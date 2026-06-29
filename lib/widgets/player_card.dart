import 'package:flutter/material.dart';

import '../models/player.dart';

// Card visuale del singolo calciatore nella lista.
class PlayerCard extends StatelessWidget {
  const PlayerCard({super.key, required this.player});

  final Player player;

  @override
  Widget build(BuildContext context) {
    // Theme.of(context) recupera gli stili globali definiti in main.dart.
    final textTheme = Theme.of(context).textTheme;

    // Il badge dipende dall'Indice AI generato dall'app.
    final badgeLabel = _badgeFor(player.appetibilityIndex);
    final badgeColor = _badgeColorFor(player.appetibilityIndex);

    return Card(
      color: Colors.white,
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        // Row dispone i figli in orizzontale: ruolo, dati giocatore, pannello AI.
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ruolo classico Fantacalcio: P, D, C, A.
            _RoleBadge(role: player.role),
            const SizedBox(width: 16),
            Expanded(
              // Expanded dice a Flutter: questa colonna puo occupare
              // tutto lo spazio orizzontale rimasto.
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    player.name,
                    // Evita che nomi lunghi rompano il layout.
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium?.copyWith(
                      color: const Color(0xFF1F2937),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    player.team,
                    style: textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Questi sono dati grezzi del listone giocatori.
                  Wrap(
                    // Wrap va a capo automaticamente se le etichette non ci stanno.
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _PlayerMetric(
                        label: 'Qt.A',
                        value: player.currentQuote.toString(),
                      ),
                      _PlayerMetric(label: 'FVM', value: player.fvm.toString()),
                      _PlayerMetric(label: 'RM', value: player.mantraRole),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Valore principe dell'app: lo teniamo visivamente separato.
            _AiIndexPanel(
              value: player.appetibilityIndex,
              badgeLabel: badgeLabel,
              badgeColor: badgeColor,
            ),
          ],
        ),
      ),
    );
  }

  // Soglie provvisorie per tradurre l'indice numerico in una fascia leggibile.
  static String _badgeFor(int value) {
    if (value >= 450) return 'TOP';
    if (value >= 380) return 'OTTIMO';
    if (value >= 300) return 'BUONO';
    return 'RISCHIO';
  }

  // Colori associati alle fasce dell'indice.
  static Color _badgeColorFor(int value) {
    if (value >= 450) return const Color(0xFF15803D);
    if (value >= 380) return const Color(0xFF16A34A);
    if (value >= 300) return const Color(0xFFF59E0B);
    return const Color(0xFFDC2626);
  }
}

// Pannello dedicato all'Indice AI su scala 0-500.
class _AiIndexPanel extends StatelessWidget {
  const _AiIndexPanel({
    required this.value,
    required this.badgeLabel,
    required this.badgeColor,
  });

  final int value;
  final String badgeLabel;
  final Color badgeColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 92,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0F2E1D),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'AI',
            style: TextStyle(
              color: Color(0xFFE5EFE6),
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w900,
              height: 1,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            '/500',
            style: TextStyle(
              color: Color(0xFFE5EFE6),
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          _IndexBadge(label: badgeLabel, color: badgeColor),
        ],
      ),
    );
  }
}

// Pallino del ruolo classico.
class _RoleBadge extends StatelessWidget {
  const _RoleBadge({required this.role});

  final String role;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      backgroundColor: const Color(0xFFE2F4E7),
      child: Text(
        role,
        style: const TextStyle(
          color: Color(0xFF166534),
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

// Piccola etichetta per i valori del listone.
class _PlayerMetric extends StatelessWidget {
  const _PlayerMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$label: $value',
        style: TextStyle(
          color: colorScheme.onSecondaryContainer,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

// Badge testuale della fascia: TOP, OTTIMO, BUONO, RISCHIO.
class _IndexBadge extends StatelessWidget {
  const _IndexBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withAlpha(45),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
