// lib/features/demandes/view_model/demande_view_model.dart

import 'package:admin_web/features/demandes/view_model/demande_service.dart';
import 'package:flutter/foundation.dart';
import '../model/demande_compte_model.dart';
import '../model/demande_detail_model.dart';

enum ViewState { idle, loading, success, error }

class DemandeViewModel extends ChangeNotifier {
  final DemandeService _service;

  DemandeViewModel({DemandeService? service})
      : _service = service ?? DemandeService();

  // ── State ──────────────────────────────────────────────────────────────────
  ViewState _state = ViewState.idle;
  ViewState _detailState = ViewState.idle;

  List<DemandeCompte> _demandes = [];
  DemandeDetail? _selectedDetail;

  String? _errorMessage;
  String _searchQuery = '';
  StatutDemande? _filterStatut;
  bool _actionLoading = false;

  // ── Getters ────────────────────────────────────────────────────────────────
  ViewState get state => _state;
  ViewState get detailState => _detailState;
  DemandeDetail? get selectedDetail => _selectedDetail;
  String? get errorMessage => _errorMessage;
  bool get actionLoading => _actionLoading;
  String get searchQuery => _searchQuery;
  StatutDemande? get filterStatut => _filterStatut;

  List<DemandeCompte> get demandes {
    return _demandes.where((d) {
      final q = _searchQuery.toLowerCase();
      final matchSearch = q.isEmpty ||
          '${d.nom} ${d.prenom}'.toLowerCase().contains(q) ||
          d.email.toLowerCase().contains(q) ||
          d.cin.contains(q);
      final matchFilter =
          _filterStatut == null || d.statut == _filterStatut;
      return matchSearch && matchFilter;
    }).toList();
  }

  int get totalEnAttente =>
      _demandes.where((d) => d.statut == StatutDemande.enAttente).length;
  int get totalApprouvees =>
      _demandes.where((d) => d.statut == StatutDemande.approuvee).length;
  int get totalRejetees =>
      _demandes.where((d) => d.statut == StatutDemande.rejetee).length;

  // ── Actions ────────────────────────────────────────────────────────────────

  Future<void> loadDemandes() async {
    _state = ViewState.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      _demandes = await _service.fetchDemandes();
      _state = ViewState.success;
    } catch (e) {
      _errorMessage = e.toString();
      _state = ViewState.error;
    }
    notifyListeners();
  }

  Future<void> selectDemande(int id) async {
    _selectedDetail = null;
    _detailState = ViewState.loading;
    notifyListeners();
    try {
      _selectedDetail = await _service.fetchDemandeDetail(id);
      _detailState = ViewState.success;
    } catch (e) {
      _errorMessage = e.toString();
      _detailState = ViewState.error;
    }
    notifyListeners();
  }

  void clearSelection() {
    _selectedDetail = null;
    _detailState = ViewState.idle;
    notifyListeners();
  }

  Future<bool> approuverDemande(int id) async {
    _actionLoading = true;
    notifyListeners();
    try {
      await _service.approuverDemande(id);
      await loadDemandes();
      _selectedDetail = null;
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _actionLoading = false;
      notifyListeners();
    }
  }

  Future<bool> rejeterDemande(int id, String motif) async {
    _actionLoading = true;
    notifyListeners();
    try {
      await _service.rejeterDemande(id, motif);
      await loadDemandes();
      _selectedDetail = null;
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _actionLoading = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setFilterStatut(StatutDemande? statut) {
    _filterStatut = statut;
    notifyListeners();
  }

  String getImageUrl(String? path) => _service.getImageUrl(path);
}