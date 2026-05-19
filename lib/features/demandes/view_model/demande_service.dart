import 'dart:convert';
import 'package:admin_web/features/demandes/model/demande_detail_model.dart';
import 'package:admin_web/features/demandes/model/identification_model.dart';
import 'package:admin_web/features/demandes/model/verification_identite_model.dart';
import 'package:http/http.dart' as http;
import '../model/demande_compte_model.dart';

class DemandeService {
  static const String _baseUrl = 'http://localhost:8080/api';

  // ══════════════════════════════════════════════════════════════════════════
  // REAL API  ← à utiliser quand le backend est prêt
  // ══════════════════════════════════════════════════════════════════════════

  Future<List<DemandeCompte>> fetchDemandes() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/admin/demandes'),
      headers: {'Content-Type': 'application/json'},
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
      return data.map((e) => DemandeCompte.fromJson(e)).toList();
    }
    throw Exception('Erreur chargement demandes: ${response.statusCode}');
  }

  Future<DemandeDetail> fetchDemandeDetail(int id) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/admin/demandes/$id'),
      headers: {'Content-Type': 'application/json'},
    );
    if (response.statusCode == 200) {
      return DemandeDetail.fromJson(
          jsonDecode(utf8.decode(response.bodyBytes)));
    }
    throw Exception('Erreur chargement détail: ${response.statusCode}');
  }
  Future<void> approuverDemande(int id) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/admin/demandes/$id/approuver'),
      headers: {'Content-Type': 'application/json'},
    );
    if (response.statusCode != 200) {
      throw Exception('Erreur approbation: ${response.statusCode}');
    }
  }

  Future<void> rejeterDemande(int id, String motif) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/admin/demandes/$id/rejeter'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'motif': motif}),
    );
    if (response.statusCode != 200) {
      throw Exception('Erreur rejet: ${response.statusCode}');
    }
  }

  String getImageUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    return '$_baseUrl/admin/images?path=${Uri.encodeComponent(path)}';
  }
}