import 'participation.dart';

class Cotisation {
  final int? id;
  final int numeroTour;
  final double montant;
  String statutCotisation;
  String datePaiement;
  final Participation participation;

  Cotisation({
    this.id,
    required this.numeroTour,
    required this.montant,
    required this.statutCotisation,
    required this.datePaiement,
    required this.participation,
  });

  factory Cotisation.fromJson(Map<String, dynamic> json) {
    return Cotisation(
      id: json['id'],
      numeroTour: json['numeroTour'] ?? 1,
      montant: (json['montant'] as num).toDouble(),
      statutCotisation: json['statutCotisation'] ?? 'EN_ATTENTE',
      datePaiement: json['datePaiement'] ?? '',
      participation: Participation.fromJson(json['participation']),
    );
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'numeroTour': numeroTour,
        'montant': montant,
        'statutCotisation': statutCotisation,
        'datePaiement': datePaiement,
        'participation': participation.toJson(),
      };
}
