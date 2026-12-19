class Utilisateur {
  final int? id;
  final String nomComplet;
  final String telephone;
  final String role;

  Utilisateur({
    this.id,
    required this.nomComplet,
    required this.telephone,
    this.role = 'ORGANISATEUR',
  });

  factory Utilisateur.fromJson(Map<String, dynamic> json) {
    return Utilisateur(
      id: json['id'],
      nomComplet: json['nomComplet'] ?? '',
      telephone: json['telephone'] ?? '',
      role: json['role'] ?? 'ORGANISATEUR',
    );
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'nomComplet': nomComplet,
        'telephone': telephone,
        'role': role,
      };
}
