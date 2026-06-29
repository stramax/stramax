import 'package:flutter/material.dart';

import '../data/sample_players.dart';
import '../models/player.dart';
import '../services/player_api.dart';
import '../widgets/player_card.dart';
import '../widgets/role_filter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

// StatefulWidget perche la schermata cambia quando cerchi o filtri.
class _HomeScreenState extends State<HomeScreen> {
  // Oggetto che sa parlare con il backend PHP.
  final PlayerApi _playerApi = const PlayerApi();

  // Testo inserito nel campo di ricerca.
  String _searchQuery = '';

  // Ruolo selezionato nei filtri: TUTTI, P, D, C, A.
  String _selectedRole = RoleFilter.allRoles.first;

  // Lista mostrata dalla schermata. Per ora usa i dati locali di fallback.
  List<Player> _players = const [];

  // _isLoading serve per disabilitare il pulsante mentre aspettiamo il server.
  bool _isLoading = false;

  // Dice alla UI se i dati arrivano dal backend o dal fallback locale.
  bool _usingBackendData = false;

  @override
  void initState() {
    super.initState();

    // Mostriamo subito qualcosa, anche se la rete e lenta o il backend non risponde.
    _players = [...samplePlayers];

    // Subito dopo il primo disegno della schermata proviamo a sostituire
    // i dati locali con quelli reali del database.
    _loadPlayersFromDb(showMessage: false);
  }

  List<Player> get _filteredPlayers {
    // Getter: e una "proprieta calcolata". Ogni volta che Flutter ridisegna
    // la schermata, qui ricalcoliamo quali giocatori mostrare.
    final normalizedQuery = _searchQuery.trim().toLowerCase();

    final players = _players.where((player) {
      final matchesName =
          normalizedQuery.isEmpty ||
          player.name.toLowerCase().contains(normalizedQuery);
      final matchesRole =
          _selectedRole == RoleFilter.allRoles.first ||
          player.role == _selectedRole;

      return matchesName && matchesRole;
    }).toList();

    // La lista resta sempre ordinata per il valore generato dall'app.
    players.sort((a, b) => b.appetibilityIndex.compareTo(a.appetibilityIndex));
    return players;
  }

  Future<void> _loadPlayersFromDb({bool showMessage = true}) async {
    // setState dice a Flutter: lo stato e cambiato, ridisegna la schermata.
    setState(() {
      _isLoading = true;
    });

    try {
      // TUTTI non viene mandato al backend; significa "nessun filtro ruolo".
      final selectedRole = _selectedRole == RoleFilter.allRoles.first
          ? null
          : _selectedRole;
      final players = await _playerApi.fetchPlayers(role: selectedRole);

      // mounted evita di aggiornare una schermata che nel frattempo e stata chiusa.
      if (!mounted) return;

      setState(() {
        _players = players;
        _usingBackendData = true;
        _isLoading = false;
      });

      if (showMessage) {
        _showMessage('Lista DB aggiornata: ${players.length} giocatori');
      }
    } catch (error) {
      if (!mounted) return;

      // Se la chiamata fallisce, l'app resta utilizzabile con i dati locali.
      setState(() {
        _players = [...samplePlayers];
        _usingBackendData = false;
        _isLoading = false;
      });

      if (showMessage) {
        _showMessage('Backend non disponibile: $error');
      }
    }
  }

  void _showMessage(String text) {
    // SnackBar = messaggio temporaneo in basso nella schermata.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    // build costruisce la UI. Viene richiamato ogni volta che cambia lo stato.
    final filteredPlayers = _filteredPlayers;

    return Scaffold(
      appBar: AppBar(title: const Text('Fantacalcio AI')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _HeroCard(),
              const SizedBox(height: 14),
              FilledButton.icon(
                // Se stiamo gia caricando, disabilitiamo il pulsante.
                onPressed: _isLoading ? null : _loadPlayersFromDb,
                icon: _isLoading
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh),
                label: Text(_isLoading ? 'Aggiornamento...' : 'Aggiorna da DB'),
              ),
              const SizedBox(height: 8),
              Text(
                _usingBackendData
                    ? 'Origine: database MySQL'
                    : 'Origine: lista locale',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: const Color(0xFF4B5563),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              RoleFilter(
                selectedRole: _selectedRole,
                onRoleSelected: (role) {
                  setState(() {
                    // Quando cambi ruolo, aggiorniamo lo stato e la lista si rifiltra.
                    _selectedRole = role;
                  });

                  // Dopo aver cambiato ruolo, chiediamo al backend la lista aggiornata.
                  _loadPlayersFromDb();
                },
              ),
              const SizedBox(height: 14),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Cerca giocatore',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  setState(() {
                    // A ogni carattere digitato, la lista viene filtrata per nome.
                    _searchQuery = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              Expanded(
                // Expanded fa occupare alla lista tutto lo spazio rimasto.
                child: filteredPlayers.isEmpty
                    ? const Center(child: Text('Nessun giocatore trovato'))
                    : ListView.separated(
                        itemCount: filteredPlayers.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          return PlayerCard(player: filteredPlayers[index]);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Card introduttiva in alto: chiarisce qual e il cuore dell'app.
class _HeroCard extends StatelessWidget {
  const _HeroCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF0F2E1D),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Indice di Appetibilita',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Gestisci il tuo listone e visualizza l’indice AI di ogni calciatore.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: const Color(0xFFE5EFE6),
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
