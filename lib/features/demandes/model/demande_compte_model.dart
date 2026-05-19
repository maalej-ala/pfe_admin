
enum StatutDemande {
  enAttente,
  approuvee,
  rejetee,
}

class DemandeCompte {
  final int id;

  final String nom;
  final String prenom;
  final String telephone;
  final String email;
  final String cin;

  final double scoreSimilarite;

  final StatutDemande statut;

  DemandeCompte({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.telephone,
    required this.email,
    required this.cin,
    required this.scoreSimilarite,
    required this.statut,
  });

  factory DemandeCompte.fromJson(
    Map<String, dynamic> json,
  ) {
    return DemandeCompte(
      id: json['id'],

      nom: json['nom'] ?? '',
      prenom: json['prenom'] ?? '',
      telephone: json['telephone'] ?? '',
      email: json['email'] ?? '',
      cin: json['cin'] ?? '',

      scoreSimilarite:
          (json['scoreSimilarite'] ?? 0)
              .toDouble(),

      statut: _parseStatut(
        json['statut'],
      ),
    );
  }

  static StatutDemande _parseStatut(
    String? value,
  ) {
    switch (value) {
      case 'APPROUVEE':
        return StatutDemande.approuvee;

      case 'REJETEE':
        return StatutDemande.rejetee;

      default:
        return StatutDemande.enAttente;
    }
  }
}