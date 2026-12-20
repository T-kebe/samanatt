import 'package:flutter/material.dart';

import '../models/utilisateur.dart';
import '../models/tontine.dart';
import '../models/participation.dart';
import '../models/cotisation.dart';
import '../services/api_service.dart';
import '../services/google_auth_service.dart';

class TontineProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final GoogleAuthService _googleAuthService = GoogleAuthService();

  Utilisateur? _utilisateurConnecte;
  String? _googleIdToken;
  List<Tontine> _tontines = [];
  List<Cotisation> _cotisationsActuelles = [];
  bool _isLoading = false;
  String? _errorMessage;
  bool _isDarkMode = false;

  Utilisateur? get utilisateurConnecte => _utilisateurConnecte;
  bool get hasGoogleSession => _googleIdToken != null;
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
        .fold(0.0, (sum, t) => sum + calculerCagnotteTour(t));
  }

  static int nombreSeancesParTourEffectif(Tontine tontine) {
    return tontine.nombreSeancesParTourEffectif;
  }

  double calculerCagnotteTour(Tontine tontine) {
    return tontine.montantCotisation *
        tontine.nombreSeancesParTourEffectif *
        tontine.participations.length;
  }

  static String libelleRythme(Tontine tontine) {
    final frequence = Tontine.normaliserFrequenceCotisation(
      tontine.frequenceCotisation,
    );
    final montant = formatMontant(tontine.montantCotisation);
    final seances = tontine.nombreSeancesParTourEffectif;
    final jour = tontine.jourCotisation?.trim();
    final String rythme;
    switch (frequence) {
      case 'HEBDOMADAIRE':
        rythme =
            '$montant FCFA / sem.${jour != null && jour.isNotEmpty ? ' ($jour)' : ''}';
      case 'QUINZAINE':
        rythme =
            '$montant FCFA / quinzaine${jour != null && jour.isNotEmpty ? ' ($jour)' : ''}';
      case 'JOURNALIER':
        rythme = '$montant FCFA / jour';
      default:
        rythme = '$montant FCFA / mois';
    }
    final bool tirageMensuel =
        (frequence == 'HEBDOMADAIRE' && seances == 4) ||
        (frequence == 'QUINZAINE' && seances == 2);
    if (tirageMensuel) {
      return '$rythme • Tirage mensuel';
    }
    if (seances > 1) {
      return '$rythme • Tirage tous les $seances cotisations';
    }
    if (frequence == 'HEBDOMADAIRE' || frequence == 'QUINZAINE') {
      return '$rythme • Tirage à chaque cotisation';
    }
    return rythme;
  }

  Participation? obtenirBeneficiaireActuel(Tontine tontine) {
    try {
      return tontine.participations.firstWhere(
        (p) => p.ordrePassage == tontine.tourActuel,
      );
    } catch (_) {
      return tontine.participations.isNotEmpty
          ? tontine.participations.first
          : null;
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

  String _cleanError(Object e) => e.toString().replaceFirst('Exception: ', '');

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  void logout() {
    _utilisateurConnecte = null;
    _googleIdToken = null;
    _tontines = [];
    _cotisationsActuelles = [];
    _errorMessage = null;
    _isLoading = false;
    notifyListeners();
  }

  // Connexion via POST /api/auth/login
  Future<bool> login(String telephone, String motDePasse) async {
    _googleIdToken = null;
    _isLoading = true;
    _errorMessage = null;
    _tontines = [];
    _cotisationsActuelles = [];
    notifyListeners();
    try {
      final currentUser = await _apiService.login(telephone, motDePasse);
      final utilisateurId = currentUser.id;
      if (utilisateurId == null) {
        throw StateError("L'identifiant de l'utilisateur est absent.");
      }
      _utilisateurConnecte = currentUser;
      await chargerTontines(utilisateurId);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _utilisateurConnecte = null;
      _tontines = [];
      _cotisationsActuelles = [];
      _errorMessage = _cleanError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> loginWithGoogle() async {
    _googleIdToken = null;
    _isLoading = true;
    _errorMessage = null;
    _tontines = [];
    _cotisationsActuelles = [];
    notifyListeners();
    try {
      final credentials = await _googleAuthService.signIn();
      if (credentials == null) {
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final displayName = credentials.displayName?.trim();
      final currentUser = await _apiService.loginWithGoogle(
        idToken: credentials.idToken,
        email: credentials.email,
        nomComplet: displayName == null || displayName.isEmpty
            ? credentials.email
            : displayName,
      );
      final utilisateurId = currentUser.id;
      if (utilisateurId == null) {
        throw StateError("L'identifiant de l'utilisateur est absent.");
      }

      _googleIdToken = credentials.idToken;
      _utilisateurConnecte = currentUser;
      await chargerTontines(utilisateurId);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _utilisateurConnecte = null;
      _googleIdToken = null;
      _tontines = [];
      _cotisationsActuelles = [];
      _errorMessage = _cleanError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateTelephone(String telephone) async {
    final utilisateurId = _utilisateurConnecte?.id;
    final idToken = _googleIdToken;
    if (utilisateurId == null || idToken == null) {
      _errorMessage = 'Vous devez être connecté pour modifier votre numéro.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _utilisateurConnecte = await _apiService.updateTelephone(
        utilisateurId,
        telephone,
        idToken: idToken,
      );
      return true;
    } catch (e) {
      _errorMessage = _cleanError(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String nomComplet,
    required String telephone,
    required String motDePasse,
  }) async {
    _googleIdToken = null;
    _isLoading = true;
    _errorMessage = null;
    _tontines = [];
    _cotisationsActuelles = [];
    notifyListeners();
    try {
      final currentUser = await _apiService.register(
        nomComplet: nomComplet,
        telephone: telephone,
        motDePasse: motDePasse,
      );
      final utilisateurId = currentUser.id;
      if (utilisateurId == null) {
        throw StateError("L'identifiant de l'utilisateur est absent.");
      }
      _utilisateurConnecte = currentUser;
      await chargerTontines(utilisateurId);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _utilisateurConnecte = null;
      _tontines = [];
      _cotisationsActuelles = [];
      _errorMessage = _cleanError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Chargement des tontines de l'utilisateur connecté
  Future<void> chargerTontines(int utilisateurId) async {
    if (_utilisateurConnecte?.id != utilisateurId) {
      _tontines = [];
      _cotisationsActuelles = [];
      _errorMessage = 'Session utilisateur invalide.';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tontines = await _apiService.fetchTontines(utilisateurId);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Chargement des cotisations du tour via GET /api/tontines/{id}/cotisations
  Future<void> chargerCotisations(int tontineId, int utilisateurId) async {
    if (_utilisateurConnecte?.id != utilisateurId) {
      _cotisationsActuelles = [];
      _errorMessage = 'Session utilisateur invalide.';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _cotisationsActuelles = await _apiService.fetchCotisationsTour(
        tontineId,
        utilisateurId,
      );
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Modification du statut via PUT /api/cotisations/{id}/statut
  Future<void> changerStatutCotisation(
    Cotisation cotisation,
    String statutCotisation,
  ) async {
    if (cotisation.id == null) return;
    final utilisateurId = _utilisateurConnecte?.id;
    if (utilisateurId == null) {
      _errorMessage = 'Vous devez être connecté pour modifier une cotisation.';
      notifyListeners();
      return;
    }
    try {
      final updated = await _apiService.updateStatutCotisation(
        cotisation.id!,
        statutCotisation,
        utilisateurId,
      );
      final index = _cotisationsActuelles.indexWhere(
        (c) => c.id == cotisation.id,
      );
      if (index != -1) {
        _cotisationsActuelles[index] = updated;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  static Map<String, dynamic> normaliserPayloadCreation(
    Map<String, dynamic> payload,
  ) {
    final normalise = Map<String, dynamic>.from(payload);
    final frequenceCotisation = Tontine.normaliserFrequenceCotisation(
      (payload['frequenceCotisation'] ?? payload['frequence'])?.toString(),
    );
    normalise['frequenceCotisation'] = frequenceCotisation;
    normalise.putIfAbsent(
      'frequence',
      () => Tontine.frequenceLegacyPourCotisation(frequenceCotisation),
    );
    final seances = (payload['nombreSeancesParTour'] as num?)?.toInt() ?? 1;
    normalise['nombreSeancesParTour'] = seances <= 0 ? 1 : seances;
    final jour = payload['jourCotisation']?.toString().trim();
    if (frequenceCotisation == 'MENSUELLE') {
      normalise['jourCotisation'] = null;
    } else if (jour == null || jour.isEmpty) {
      normalise['jourCotisation'] = 'Mardi';
    } else {
      normalise['jourCotisation'] = jour;
    }
    return normalise;
  }

  // Création d'une tontine via POST /api/tontines
  Future<bool> creerTontine(Map<String, dynamic> createTontinePayload) async {
    final utilisateurId = _utilisateurConnecte?.id;
    if (utilisateurId == null) {
      _errorMessage = 'Vous devez être connecté pour créer une tontine.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _apiService.createTontine({
        ...normaliserPayloadCreation(createTontinePayload),
        'utilisateurId': utilisateurId,
      });
      await chargerTontines(utilisateurId);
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
    final utilisateurId = _utilisateurConnecte?.id;
    if (utilisateurId == null) {
      _errorMessage = 'Vous devez être connecté pour clôturer un tour.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _apiService.passerAuTourSuivant(tontineId, utilisateurId);
      await chargerTontines(utilisateurId);
      await chargerCotisations(tontineId, utilisateurId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> definirBeneficiaireActuel(
    int tontineId,
    int participationId,
  ) async {
    final utilisateurId = _utilisateurConnecte?.id;
    if (utilisateurId == null) {
      _errorMessage = 'Vous devez être connecté pour modifier le bénéficiaire.';
      notifyListeners();
      return false;
    }

    try {
      final tontineMaj = await ApiService.changerBeneficiaireActuel(
        tontineId,
        participationId,
        utilisateurId,
      );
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
