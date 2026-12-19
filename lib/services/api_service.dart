import 'dart:convert';
import 'package:flutter/foundation.dart';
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
      body: jsonEncode({
        'telephone': telephone,
        'motDePasse': motDePasse,
      }),
    );
    if (response.statusCode == 200) {
      return Utilisateur.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Identifiants incorrects (${response.statusCode})');
    }
  }

  // GET /api/tontines
  Future<List<Tontine>> fetchTontines() async {
    final response = await http.get(Uri.parse('$baseUrl/tontines'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
      return data.map((json) => Tontine.fromJson(json)).toList();
    } else {
      throw Exception('Erreur lors du chargement des tontines (${response.statusCode})');
    }
  }

  // GET /api/tontines/{id}
  Future<Tontine> fetchTontineById(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/tontines/$id'));
    if (response.statusCode == 200) {
      return Tontine.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Tontine introuvable (${response.statusCode})');
    }
  }

  // GET /api/tontines/{id}/cotisations
  Future<List<Cotisation>> fetchCotisationsTour(int tontineId) async {
    final response = await http.get(Uri.parse('$baseUrl/tontines/$tontineId/cotisations'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
      return data.map((json) => Cotisation.fromJson(json)).toList();
    } else {
      throw Exception('Erreur lors du chargement des cotisations (${response.statusCode})');
    }
  }

  // PUT /api/cotisations/{id}/statut
  Future<Cotisation> updateStatutCotisation(int cotisationId, String statutCotisation) async {
    final response = await http.put(
      Uri.parse('$baseUrl/cotisations/$cotisationId/statut'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'statutCotisation': statutCotisation,
      }),
    );
    if (response.statusCode == 200) {
      return Cotisation.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Impossible de modifier le statut (${response.statusCode})');
    }
  }

  // POST /api/tontines
  Future<Tontine> createTontine(Map<String, dynamic> createTontinePayload) async {
    final response = await http.post(
      Uri.parse('$baseUrl/tontines'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(createTontinePayload),
    );
    if (response.statusCode == 201 || response.statusCode == 200) {
      return Tontine.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Erreur lors de la création de la tontine (${response.statusCode})');
    }
  }

  // POST /api/tontines/{id}/tour-suivant
  Future<Tontine> passerAuTourSuivant(int tontineId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/tontines/$tontineId/tour-suivant'),
    );
    if (response.statusCode == 200) {
      return Tontine.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Impossible de passer au tour suivant (${response.statusCode})');
    }
  }
    static Future<Tontine> changerBeneficiaireActuel(
    int tontineId,
    int participationId,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/tontines/$tontineId/beneficiaire/$participationId'),
      headers: {'Content-Type': 'application/json'},

    );
    if (response.statusCode == 200) {
      return Tontine.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    }
    throw Exception('Impossible de modifier le bénéficiaire (${response.statusCode})');
  }
}
