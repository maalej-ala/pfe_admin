// lib/features/demandes/model/demande_detail_model.dart

import 'demande_compte_model.dart'; // pour réutiliser StatutDemande

// Fonction partagée de parsing du statut (évite de dépendre de _parseStatut privé)
StatutDemande _parseStatut(String? value) {
  switch (value) {
    case 'APPROUVEE':
      return StatutDemande.approuvee;
    case 'REJETEE':
      return StatutDemande.rejetee;
    default:
      return StatutDemande.enAttente;
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// SUB-MODELS
// ══════════════════════════════════════════════════════════════════════════════

class IdentificationDetail {
  final String cin;
  final String civilite;
  final String dateExpiration;
  final String dateNaissance;
  final String email;
  final String nom;
  final String prenom;
  final String telephone;

  const IdentificationDetail({
    required this.cin,
    required this.civilite,
    required this.dateExpiration,
    required this.dateNaissance,
    required this.email,
    required this.nom,
    required this.prenom,
    required this.telephone,
  });

  factory IdentificationDetail.fromJson(Map<String, dynamic> j) =>
      IdentificationDetail(
        cin: j['cin'] ?? '',
        civilite: j['civilite'] ?? '',
        dateExpiration: j['dateExpiration'] ?? '',
        dateNaissance: j['dateNaissance'] ?? '',
        email: j['email'] ?? '',
        nom: j['nom'] ?? '',
        prenom: j['prenom'] ?? '',
        telephone: j['telephone'] ?? '',
      );
}

// ─────────────────────────────────────────────────────────────────────────────

class AdresseDetail {
  final String adresse;
  final String paysNom;
  final String gouvernorat;
  final String codePostal;

  const AdresseDetail({
    required this.adresse,
    required this.paysNom,
    required this.gouvernorat,
    required this.codePostal,
  });

  factory AdresseDetail.fromJson(Map<String, dynamic> j) => AdresseDetail(
        adresse: j['adresse'] ?? '',
        paysNom: j['paysNom'] ?? '',
        gouvernorat: j['gouvernorat'] ?? '',
        codePostal: j['codePostal'] ?? '',
      );
}

// ─────────────────────────────────────────────────────────────────────────────

class SituationPersonnelleDetail {
  final String nationalite;
  final String statutCivil;
  final String statutResidence;
  final int nbEnfants;

  const SituationPersonnelleDetail({
    required this.nationalite,
    required this.statutCivil,
    required this.statutResidence,
    required this.nbEnfants,
  });

  factory SituationPersonnelleDetail.fromJson(Map<String, dynamic> j) =>
      SituationPersonnelleDetail(
        nationalite: j['nationalite'] ?? '',
        statutCivil: j['statutCivil'] ?? '',
        statutResidence: j['statutResidence'] ?? '',
        nbEnfants: j['nbEnfants'] ?? 0,
      );
}

// ─────────────────────────────────────────────────────────────────────────────

class SituationProfessionnelleDetail {
  final String categorieSocioPro;
  final String revenu;
  final String natureActivite;
  final String secteurActivite;

  const SituationProfessionnelleDetail({
    required this.categorieSocioPro,
    required this.revenu,
    required this.natureActivite,
    required this.secteurActivite,
  });

  factory SituationProfessionnelleDetail.fromJson(Map<String, dynamic> j) =>
      SituationProfessionnelleDetail(
        categorieSocioPro: j['categorieSocioPro'] ?? '',
        revenu: j['revenu']?.toString() ?? '',
        natureActivite: j['natureActivite'] ?? '',
        secteurActivite: j['secteurActivite'] ?? '',
      );
}

// ─────────────────────────────────────────────────────────────────────────────

class VerificationIdentiteDetail {
  final bool estClientAutreBanque;

  /// Nom de fichier uniquement — construire l'URL via DemandeService.getImageUrl()
  final String photoVisageLivePath;

  const VerificationIdentiteDetail({
    required this.estClientAutreBanque,
    required this.photoVisageLivePath,
  });

  factory VerificationIdentiteDetail.fromJson(Map<String, dynamic> j) =>
      VerificationIdentiteDetail(
        estClientAutreBanque: j['estClientAutreBanque'] ?? false,
        photoVisageLivePath: j['photoVisageLivePath'] ?? '',
      );
}

// ─────────────────────────────────────────────────────────────────────────────

class OcrDetail {
  final String nom;
  final String prenom;
  final String numeroCin;
  final String dateNaissance;
  final String dateExpiration;
  final String sexe;

  /// Nom de fichier uniquement — construire l'URL via DemandeService.getImageUrl()
  final String photoCinPath;

  const OcrDetail({
    required this.nom,
    required this.prenom,
    required this.numeroCin,
    required this.dateNaissance,
    required this.dateExpiration,
    required this.sexe,
    required this.photoCinPath,
  });

  factory OcrDetail.fromJson(Map<String, dynamic> j) => OcrDetail(
        nom: j['nom'] ?? '',
        prenom: j['prenom'] ?? '',
        numeroCin: j['numeroCin'] ?? '',
        dateNaissance: j['dateNaissance'] ?? '',
        dateExpiration: j['dateExpiration'] ?? '',
        sexe: j['sexe'] ?? '',
        photoCinPath: j['photoCinPath'] ?? '',
      );
}

// ─────────────────────────────────────────────────────────────────────────────

class OcrDiscrepancy {
  final String champ;
  final String valeurUtilisateur;
  final String valeurOcr;

  const OcrDiscrepancy({
    required this.champ,
    required this.valeurUtilisateur,
    required this.valeurOcr,
  });
}

// ══════════════════════════════════════════════════════════════════════════════
// MAIN DETAIL MODEL
// ══════════════════════════════════════════════════════════════════════════════

class DemandeDetail {
  final int id;
  final StatutDemande statut;
  final double scoreSimilarite;
  final IdentificationDetail identification;
  final AdresseDetail adresse;
  final SituationPersonnelleDetail situationPersonnelle;
  final SituationProfessionnelleDetail situationProfessionnelle;
  final VerificationIdentiteDetail verificationIdentite;
  final OcrDetail ocr;

  const DemandeDetail({
    required this.id,
    required this.statut,
    required this.scoreSimilarite,
    required this.identification,
    required this.adresse,
    required this.situationPersonnelle,
    required this.situationProfessionnelle,
    required this.verificationIdentite,
    required this.ocr,
  });

  // ── Raccourcis utiles dans la vue ─────────────────────────────────────────
  String get nom => identification.nom;
  String get prenom => identification.prenom;
  String get email => identification.email;
  String get cin => identification.cin;

  // ── Différences OCR calculées à la volée ─────────────────────────────────
  List<OcrDiscrepancy> get discrepancesOcr {
    final list = <OcrDiscrepancy>[];

    void _check(String champ, String userVal, String ocrVal) {
      if (ocrVal.isNotEmpty &&
          userVal.trim().toLowerCase() != ocrVal.trim().toLowerCase()) {
        list.add(OcrDiscrepancy(
          champ: champ,
          valeurUtilisateur: userVal,
          valeurOcr: ocrVal,
        ));
      }
    }

    _check('Nom', identification.nom, ocr.nom);
    _check('Prénom', identification.prenom, ocr.prenom);
    _check('Numéro CIN', identification.cin, ocr.numeroCin);
    _check('Date de naissance', identification.dateNaissance, ocr.dateNaissance);
    _check('Date d\'expiration', identification.dateExpiration, ocr.dateExpiration);

    return list;
  }

  // ── Désérialisation ───────────────────────────────────────────────────────
  factory DemandeDetail.fromJson(Map<String, dynamic> j) => DemandeDetail(
        id: j['id'] ?? 0,
        statut: _parseStatut(j['statut']),
        scoreSimilarite: (j['scoreSimilarite'] ?? 0).toDouble(),
        identification: IdentificationDetail.fromJson(
            (j['identification'] as Map<String, dynamic>?) ?? {}),
        adresse: AdresseDetail.fromJson(
            (j['adresse'] as Map<String, dynamic>?) ?? {}),
        situationPersonnelle: SituationPersonnelleDetail.fromJson(
            (j['situationPersonnelle'] as Map<String, dynamic>?) ?? {}),
        situationProfessionnelle: SituationProfessionnelleDetail.fromJson(
            (j['situationProfessionnelle'] as Map<String, dynamic>?) ?? {}),
        verificationIdentite: VerificationIdentiteDetail.fromJson(
            (j['verificationIdentite'] as Map<String, dynamic>?) ?? {}),
        ocr: OcrDetail.fromJson(
            (j['ocr'] as Map<String, dynamic>?) ?? {}),
      );
}