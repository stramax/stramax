import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/player.dart';

// Servizio responsabile delle chiamate HTTP verso il backend PHP.
// La UI non deve sapere come sono fatti gli URL o il JSON: chiede solo
// "dammi i giocatori" e riceve una lista di oggetti Player.
class PlayerApi {
  const PlayerApi({
    // API_BASE_URL puo essere passato da terminale con:
    // flutter run -d chrome --dart-define=API_BASE_URL=https://...
    // Se non lo passi, usa il backend Aruba.
    this.baseUrl = const String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'https://www.itsservices.it/fanta_ai_backend/api',
    ),
  });

  final String baseUrl;

  // Future significa: questa funzione non restituisce subito il risultato,
  // perche deve aspettare la risposta del server.
  Future<List<Player>> fetchPlayers({String? role}) async {
    if (baseUrl.trim().isEmpty) {
      throw const PlayerApiException('API_BASE_URL non configurato');
    }

    // Il parametro "_" cambia a ogni chiamata: serve a evitare cache del browser.
    final queryParameters = <String, String>{
      '_': DateTime.now().millisecondsSinceEpoch.toString(),
    };

    // Se l'utente ha selezionato P/D/C/A, chiediamo al backend solo quel ruolo.
    // Se role e null, il backend restituisce tutti i giocatori.
    if (role != null && role.isNotEmpty) {
      queryParameters['role'] = role;
    }

    // Costruisce l'URL finale, per esempio:
    // https://www.itsservices.it/fanta_ai_backend/api/players.php?role=P
    final uri = Uri.parse(
      '$baseUrl/players.php',
    ).replace(queryParameters: queryParameters);

    // Chiamata GET vera e propria. "Accept: application/json" dice al server
    // che ci aspettiamo una risposta JSON.
    final response = await http.get(
      uri,
      headers: const {'Accept': 'application/json'},
    );

    // Se il server risponde 404/500/ecc. fermiamo il flusso e facciamo
    // gestire l'errore alla schermata.
    if (response.statusCode != 200) {
      throw PlayerApiException('HTTP ${response.statusCode}');
    }

    // Con utf8.decode gestiamo correttamente accenti e caratteri italiani.
    final body = jsonDecode(utf8.decode(response.bodyBytes));

    // Il backend deve rispondere con { success: true, data: [...] }.
    if (body is! Map<String, dynamic> || body['success'] != true) {
      throw const PlayerApiException('Risposta API non valida');
    }

    final data = body['data'];

    if (data is! List) {
      throw const PlayerApiException('Lista giocatori mancante');
    }

    // Trasforma ogni riga JSON in un oggetto Player usabile dalla UI.
    return data.whereType<Map<String, dynamic>>().map(Player.fromJson).toList();
  }
}

// Eccezione semplice: ci permette di mostrare un messaggio leggibile
// quando qualcosa va storto nella chiamata API.
class PlayerApiException implements Exception {
  const PlayerApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
