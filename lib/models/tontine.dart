import 'utilisateur.dart';
import 'participation.dart';

class Tontine {
  final int? id;
  final String nomTontine;
  final double montantCotisation;
  final String frequence;
  final String frequenceCotisation;
  final String? jourCotisation;
  final int nombreSeancesParTour;
  int tourActuel;
  String statutTontine;
  final String? dateCreation;
  final Utilisateur? utilisateur;
  final List<Participation> participations;

  Tontine({
    this.id,
    required this.nomTontine,
    required this.montantCotisation,
    required this.frequence,
    this.frequenceCotisation = 'MENSUELLE',
    this.jourCotisation,
    this.nombreSeancesParTour = 1,
    this.tourActuel = 1,
    this.statutTontine = 'EN_COURS',
    this.dateCreation,
    this.utilisateur,
    required this.participations,
  });

  int get nombreSeancesParTourEffectif =>
      nombreSeancesParTour <= 0 ? 1 : nombreSeancesParTour;

  static String normaliserFrequenceCotisation(String? valeur) {
    switch (valeur?.trim().toUpperCase()) {
      case 'HEBDOMADAIRE':
        return 'HEBDOMADAIRE';
      case 'QUINZAINE':
        return 'QUINZAINE';
      case 'JOURNALIER':
        return 'JOURNALIER';
      default:
        return 'MENSUELLE';
    }
  }

  static String frequenceLegacyPourCotisation(String frequenceCotisation) {
    switch (normaliserFrequenceCotisation(frequenceCotisation)) {
      case 'HEBDOMADAIRE':
        return 'HEBDOMADAIRE';
      case 'QUINZAINE':
        return 'QUINZAINE';
      case 'JOURNALIER':
        return 'JOURNALIER';
      default:
        return 'MENSUEL';
    }
  }

  factory Tontine.fromJson(Map<String, dynamic> json) {
    var list = (json['membres'] ?? json['participations']) as List? ?? [];
    final frequenceCotisation = normaliserFrequenceCotisation(
      (json['frequenceCotisation'] ?? json['frequence']) as String?,
    );
    final seancesBrutes = (json['nombreSeancesParTour'] as num?)?.toInt() ?? 1;
    return Tontine(
      id: json['id'],
      nomTontine: json['nomTontine'] ?? '',
      montantCotisation: (json['montantCotisation'] as num).toDouble(),
      frequence:
          json['frequence'] ??
          frequenceLegacyPourCotisation(frequenceCotisation),
      frequenceCotisation: frequenceCotisation,
      jourCotisation: json['jourCotisation'] as String?,
      nombreSeancesParTour: seancesBrutes <= 0 ? 1 : seancesBrutes,
      tourActuel: json['tourActuel'] ?? 1,
      statutTontine: json['statutTontine'] ?? 'EN_COURS',
      dateCreation: json['dateCreation'],
      utilisateur: json['utilisateur'] != null
          ? Utilisateur.fromJson(json['utilisateur'])
          : null,
      participations: list.map((i) => Participation.fromJson(i)).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'nomTontine': nomTontine,
    'montantCotisation': montantCotisation,
    'frequence': frequence,
    'frequenceCotisation': frequenceCotisation,
    if (jourCotisation != null) 'jourCotisation': jourCotisation,
    'nombreSeancesParTour': nombreSeancesParTourEffectif,
    'tourActuel': tourActuel,
    'statutTontine': statutTontine,
    if (dateCreation != null) 'dateCreation': dateCreation,
    if (utilisateur != null) 'utilisateur': utilisateur!.toJson(),
    'participations': participations.map((p) => p.toJson()).toList(),
  };
}
