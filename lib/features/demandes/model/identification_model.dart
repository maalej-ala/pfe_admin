class Identification {
  final String civilite;
  final String nom;
  final String prenom;
  final String telephone;
  final String email;
  final String dateNaissance;

  Identification({
    required this.civilite,
    required this.nom,
    required this.prenom,
    required this.telephone,
    required this.email,
    required this.dateNaissance,
  });

  factory Identification.fromJson(Map<String, dynamic> json) {
    return Identification(
      civilite: json['civilite'] ?? '',
      nom: json['nom'] ?? '',
      prenom: json['prenom'] ?? '',
      telephone: json['telephone'] ?? '',
      email: json['email'] ?? '',
      dateNaissance: json['dateNaissance'] ?? '',
    );
  }
    String get fullName => '$nom $prenom';

}