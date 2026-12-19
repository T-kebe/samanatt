import 'package:flutter/material.dart';
import '../models/utilisateur.dart';
import '../models/tontine.dart';
import '../models/participation.dart';
import '../models/cotisation.dart';
import '../services/api_service.dart';

class TontineProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  Utilisateur? _utilisateurConnecte;
  List<Tontine> _tontines = [];
  List<Cotisation> _cotisationsActuelles = [];
  bool _isLoading = false;
  String? _errorMessage;
  bool _isDarkMode = false;

  Utilisateur? get utilisateurConnecte => _utilisateurConnecte;
  List<Tontine> get tontines => _tontines;
  List<Cotisation> get cotisationsActuelles => _cotisationsActuelles;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isDarkMode => _isDarkMode;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  // Calculs basés strictement sur tes attributs
  double get cagnotteGlobaleActive {
    return _tontines
        .where((t) => t.statutTontine == 'EN_COURS')
        .fold(0.0, (sum, t) => sum + (t.montantCotisation * t.participations.length));
  }

  double calculerCagnotteTour(Tontine tontine) {
    return tontine.montantCotisation * tontine.participations.length;
  }

  Participation? obtenirBeneficiaireActuel(Tontine tontine) {
    try {
      return tontine.participations.firstWhere(
        (p) => p.ordrePassage == tontine.tourActuel,
      );
    } catch (_) {
      return tontine.participations.isNotEmpty ? tontine.participations.first : null;
    }
  }

  // Formatage tabulaire des montants en FCFA (ex: 430000 -> "430 000")
  static String formatMontant(double montant) {
    final int val = montant.round();
    return val.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]} ',
        );
  }

  // Connexion via POST /api/auth/login
  Future<bool> login(String telephone, String motDePasse) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _utilisateurConnecte = await _apiService.login(telephone, motDePasse);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Chargement des tontines via GET /api/tontines
  Future<void> chargerTontines() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tontines = await _apiService.fetchTontines();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Chargement des cotisations du tour via GET /api/tontines/{id}/cotisations
  Future<void> chargerCotisations(int tontineId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _cotisationsActuelles = await _apiService.fetchCotisationsTour(tontineId);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Modification du statut via PUT /api/cotisations/{id}/statut
  Future<void> changerStatutCotisation(Cotisation cotisation, String statutCotisation) async {
    if (cotisation.id == null) return;
    try {
      final updated = await _apiService.updateStatutCotisation(cotisation.id!, statutCotisation);
      final index = _cotisationsActuelles.indexWhere((c) => c.id == cotisation.id);
      if (index != -1) {
        _cotisationsActuelles[index] = updated;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Création d'une tontine via POST /api/tontines
  Future<bool> creerTontine(Map<String, dynamic> createTontinePayload) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _apiService.createTontine(createTontinePayload);
      await chargerTontines();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Passage au tour suivant via POST /api/tontines/{id}/tour-suivant
  Future<bool> cloturerTour(int tontineId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _apiService.passerAuTourSuivant(tontineId);
      await chargerTontines();
      await chargerCotisations(tontineId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
    Future<bool> definirBeneficiaireActuel(int tontineId, int participationId) async {
    try {
      final tontineMaj =
          await ApiService.changerBeneficiaireActuel(tontineId, participationId);
      final index = _tontines.indexWhere((t) => t.id == tontineId);
      if (index != -1) {
        _tontines[index] = tontineMaj;
      }
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}
