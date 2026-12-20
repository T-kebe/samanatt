import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/utilisateur.dart';
import '../models/tontine.dart';
import '../models/cotisation.dart';

class ApiService {
  static String get baseUrl => 'http://localhost:8080/api';

  // POST /api/auth/login
  Future<Utilisateur> login(String telephone, String motDePasse) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'telephone': telephone, 'motDePasse': motDePasse}),
    );
    if (response.statusCode == 200) {
      return Utilisateur.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Identifiants incorrects (${response.statusCode})');
    }
  }

  // POST /api/auth/google
  Future<Utilisateur> loginWithGoogle({
    required String idToken,
    required String email,
    required String nomComplet,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/google'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'idToken': idToken,
        'email': email,
        'nomComplet': nomComplet,
      }),
    );
    if (response.statusCode == 200) {
      return Utilisateur.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    }
    throw Exception(_authErrorMessage(response));
  }

  // PUT /api/auth/utilisateurs/{id}/telephone
  Future<Utilisateur> updateTelephone(
    int utilisateurId,
    String telephone, {
    required String idToken,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/auth/utilisateurs/$utilisateurId/telephone'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'telephone': telephone, 'idToken': idToken}),
    );
    if (response.statusCode == 200) {
      return Utilisateur.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    }
    throw Exception(_authErrorMessage(response));
  }

  // POST /api/auth/register
  Future<Utilisateur> register({
    required String nomComplet,
    required String telephone,
    required String motDePasse,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nomComplet': nomComplet,
        'telephone': telephone,
        'motDePasse': motDePasse,
      }),
    );
    if (response.statusCode == 201 || response.statusCode == 200) {
      return Utilisateur.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    }
    throw Exception(_authErrorMessage(response));
  }

  String _authErrorMessage(http.Response response) {
    try {
      final body = utf8.decode(response.bodyBytes);
      if (body.isNotEmpty) {
        final decoded = jsonDecode(body);
        if (decoded is Map<String, dynamic>) {
          final message =
              decoded['message'] ?? decoded['error'] ?? decoded['detail'];
          if (message != null && message.toString().isNotEmpty) {
            return message.toString();
          }
        } else if (decoded is String && decoded.isNotEmpty) {
          return decoded;
        }
      }
    } catch (_) {
      // Le corps n'est pas du JSON exploitable : on garde le fallback.
    }
    if (response.statusCode == 409) {
      return 'Ce numéro de téléphone est déjà inscrit';
    }
    return "Impossible d'effectuer l'opération (${response.statusCode})";
  }

  // GET /api/tontines/utilisateur/{utilisateurId}
  Future<List<Tontine>> fetchTontines(int utilisateurId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/tontines/utilisateur/$utilisateurId'),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
      return data.map((json) => Tontine.fromJson(json)).toList();
    } else {
      throw Exception(
        'Erreur lors du chargement des tontines (${response.statusCode})',
      );
    }
  }

  // GET /api/tontines/{id}?utilisateurId={utilisateurId}
  Future<Tontine> fetchTontineById(int id, int utilisateurId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/tontines/$id?utilisateurId=$utilisateurId'),
    );
    if (response.statusCode == 200) {
      return Tontine.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Tontine introuvable (${response.statusCode})');
    }
  }

  // GET /api/tontines/{id}/cotisations?utilisateurId={utilisateurId}
  Future<List<Cotisation>> fetchCotisationsTour(
    int tontineId,
    int utilisateurId,
  ) async {
    final response = await http.get(
      Uri.parse(
        '$baseUrl/tontines/$tontineId/cotisations?utilisateurId=$utilisateurId',
      ),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
      return data.map((json) => Cotisation.fromJson(json)).toList();
    } else {
      throw Exception(
        'Erreur lors du chargement des cotisations (${response.statusCode})',
      );
    }
  }

  // PUT /api/cotisations/{id}/statut
  Future<Cotisation> updateStatutCotisation(
    int cotisationId,
    String statutCotisation,
    int utilisateurId,
  ) async {
    final response = await http.put(
      Uri.parse(
        '$baseUrl/cotisations/$cotisationId/statut?utilisateurId=$utilisateurId',
      ),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'statutCotisation': statutCotisation}),
    );
    if (response.statusCode == 200) {
      return Cotisation.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception(
        'Impossible de modifier le statut (${response.statusCode})',
      );
    }
  }

  // POST /api/tontines (frequenceCotisation, jourCotisation,
  // nombreSeancesParTour sont transmis tels quels dans le payload JSON)
  Future<Tontine> createTontine(
    Map<String, dynamic> createTontinePayload,
  ) async {
    final payload = Map<String, dynamic>.from(createTontinePayload);
    final frequenceCotisation = Tontine.normaliserFrequenceCotisation(
      (payload['frequenceCotisation'] ?? payload['frequence'])?.toString(),
    );
    payload.putIfAbsent('frequenceCotisation', () => frequenceCotisation);
    payload.putIfAbsent(
      'frequence',
      () => Tontine.frequenceLegacyPourCotisation(frequenceCotisation),
    );
    payload.putIfAbsent('nombreSeancesParTour', () => 1);
    final response = await http.post(
      Uri.parse('$baseUrl/tontines'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    if (response.statusCode == 201 || response.statusCode == 200) {
      return Tontine.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception(
        'Erreur lors de la création de la tontine (${response.statusCode})',
      );
    }
  }

  // POST /api/tontines/{id}/tour-suivant
  Future<Tontine> passerAuTourSuivant(int tontineId, int utilisateurId) async {
    final response = await http.post(
      Uri.parse(
        '$baseUrl/tontines/$tontineId/tour-suivant?utilisateurId=$utilisateurId',
      ),
    );
    if (response.statusCode == 200) {
      return Tontine.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception(
        'Impossible de passer au tour suivant (${response.statusCode})',
      );
    }
  }

  static Future<Tontine> changerBeneficiaireActuel(
    int tontineId,
    int participationId,
    int utilisateurId,
  ) async {
    final response = await http.put(
      Uri.parse(
        '$baseUrl/tontines/$tontineId/beneficiaire/$participationId'
        '?utilisateurId=$utilisateurId',
      ),
      headers: {'Content-Type': 'application/json'},
    );
    if (response.statusCode == 200) {
      return Tontine.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    }
    throw Exception(
      'Impossible de modifier le bénéficiaire (${response.statusCode})',
    );
  }
}
