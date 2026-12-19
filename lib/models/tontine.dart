import 'utilisateur.dart';
import 'participation.dart';

class Tontine {
  final int? id;
  final String nomTontine;
  final double montantCotisation;
  final String frequence;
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
    this.tourActuel = 1,
    this.statutTontine = 'EN_COURS',
    this.dateCreation,
    this.utilisateur,
    required this.participations,
  });

  factory Tontine.fromJson(Map<String, dynamic> json) {
    var list = (json['membres'] ?? json['participations']) as List? ?? [];
    return Tontine(
      id: json['id'],
      nomTontine: json['nomTontine'] ?? '',
      montantCotisation: (json['montantCotisation'] as num).toDouble(),
      frequence: json['frequence'] ?? '',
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
        'tourActuel': tourActuel,
        'statutTontine': statutTontine,
        if (dateCreation != null) 'dateCreation': dateCreation,
        if (utilisateur != null) 'utilisateur': utilisateur!.toJson(),
        'participations': participations.map((p) => p.toJson()).toList(),
      };
}
