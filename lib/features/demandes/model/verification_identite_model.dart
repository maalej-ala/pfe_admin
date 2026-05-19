import 'package:admin_web/features/demandes/model/identification_model.dart';

class VerificationIdentite {
  final int id;
  final String cin;
  final String dateDelivrance;
  final bool estClientAutreBanque;

  final String? photoCinPath;
  final String? photoVisageCinPath;
  final String? photoVisageLivePath;

  final Identification identification;

  VerificationIdentite({
    required this.id,
    required this.cin,
    required this.dateDelivrance,
    required this.estClientAutreBanque,
    this.photoCinPath,
    this.photoVisageCinPath,
    this.photoVisageLivePath,
    required this.identification,
  });

  factory VerificationIdentite.fromJson(Map<String, dynamic> json) {
    return VerificationIdentite(
      id: json['id'] ?? 0,
      cin: json['cin'] ?? '',
      dateDelivrance: json['dateDelivrance'] ?? '',
      estClientAutreBanque: json['estClientAutreBanque'] ?? false,
      photoCinPath: json['photoCinPath'],
      photoVisageCinPath: json['photoVisageCinPath'],
      photoVisageLivePath: json['photoVisageLivePath'],
      identification: Identification.fromJson(json['identification'] ?? {}),
    );
  }
}