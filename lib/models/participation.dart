
class Participation {
  final int? id;
  final String nomMembre;
  final String telephoneMembre;
  int ordrePassage;
  bool aDejaEncaisse;

  Participation({
    this.id,
    required this.nomMembre,
    required this.telephoneMembre,
    required this.ordrePassage,
    this.aDejaEncaisse = false,
  });

  factory Participation.fromJson(Map<String, dynamic> json) {
    return Participation(
      id: json['id'],
      nomMembre: json['nomMembre'] ?? '',
      telephoneMembre: json['telephoneMembre'] ?? '',
      ordrePassage: json['ordrePassage'] ?? 1,
      aDejaEncaisse: json['aDejaEncaisse'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'nomMembre': nomMembre,
        'telephoneMembre': telephoneMembre,
        'ordrePassage': ordrePassage,
        'aDejaEncaisse': aDejaEncaisse,
      };
}