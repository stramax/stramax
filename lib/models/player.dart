// Modello dati del calciatore.
// Gli stessi campi saranno popolati dalle API backend.
class Player {
  const Player({
    required this.id,
    required this.role,
    required this.mantraRole,
    required this.name,
    required this.team,
    required this.currentQuote,
    required this.fvm,
    required this.appetibilityIndex,
  });

  // Chiave stabile del giocatore.
  final int id;

  // Ruolo classico e ruolo mantra.
  final String role;
  final String mantraRole;

  // Nome e squadra.
  final String name;
  final String team;

  // Quotazione attuale e FVM.
  final int currentQuote;
  final int fvm;

  // Valore generato dall'app su scala 0-500.
  // Ora usa un proxy provvisorio, poi verra calcolato dal nostro algoritmo AI.
  final int appetibilityIndex;

  // Factory constructor: costruisce un Player partendo dal JSON ricevuto
  // dal backend PHP.
  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      id: _asInt(json['id']),
      role: _asString(json['role'] ?? json['role_classic']),
      mantraRole: _asString(json['mantraRole'] ?? json['role_mantra']),
      name: _asString(json['name']),
      team: _asString(json['team']),
      currentQuote: _asInt(json['currentQuote'] ?? json['qt_a']),
      fvm: _asInt(json['fvm']),
      appetibilityIndex: _asInt(
        json['appetibilityIndex'] ?? json['appetibility_index'],
      ),
    );
  }

  // Il backend puo mandarci numeri come int, double o stringhe.
  // Questa funzione li normalizza sempre a int.
  static int _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) return num.tryParse(value)?.round() ?? 0;
    return 0;
  }

  // Converte qualsiasi valore semplice in stringa, evitando null nella UI.
  static String _asString(Object? value) {
    return value?.toString() ?? '';
  }
}
