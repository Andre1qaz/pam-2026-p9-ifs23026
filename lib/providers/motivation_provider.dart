import 'package:flutter/material.dart';
import '../data/models/motivation_model.dart';
import '../data/services/motivation_service.dart';

/// Provider untuk manajemen state motivasi.
/// Menangani: fetch list (dengan infinite scroll), generate, error, loading.
class MotivationProvider extends ChangeNotifier {
  // ── State ─────────────────────────────────────────────────────────
  List<Motivation> _motivations = [];
  int _page = 1;
  bool _isLoading = false;
  bool _isGenerating = false;
  bool _hasMore = true;
  String? _errorMessage;
  String? _generateError;

  // ── Getters ──────────────────────────────────────────────────────
  List<Motivation> get motivations => _motivations;
  bool get isLoading => _isLoading;
  bool get isGenerating => _isGenerating;
  bool get hasMore => _hasMore;
  String? get errorMessage => _errorMessage;
  String? get generateError => _generateError;

  // ── Fetch List (Infinite Scroll) ─────────────────────────────────
  /// Memuat halaman berikutnya. Guard: skip jika sedang loading atau
  /// sudah tidak ada data lagi.
  Future<void> fetchMotivations() async {
    if (_isLoading || !_hasMore) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await MotivationService.getMotivations(_page);
      final List data = result['data'] as List;

      if (data.isEmpty) {
        _hasMore = false;
      } else {
        _motivations.addAll(
          data.map((e) => Motivation.fromJson(e as Map<String, dynamic>)),
        );
        _page++;
      }
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Generate Motivasi via AI ──────────────────────────────────────
  /// Kirim request generate, lalu reset dan fetch ulang list.
  Future<bool> generate(String theme, int total) async {
    _isGenerating = true;
    _generateError = null;
    notifyListeners();

    try {
      await MotivationService.generateMotivations(theme, total);

      // Reset state list agar fetch dari halaman 1
      _motivations.clear();
      _page = 1;
      _hasMore = true;
      _isGenerating = false;
      notifyListeners();

      // Fetch ulang data terbaru
      await fetchMotivations();
      return true;
    } catch (e) {
      _generateError = e.toString().replaceFirst('Exception: ', '');
      _isGenerating = false;
      notifyListeners();
      return false;
    }
  }

  // ── Reset ─────────────────────────────────────────────────────────
  void reset() {
    _motivations.clear();
    _page = 1;
    _hasMore = true;
    _errorMessage = null;
    _generateError = null;
    notifyListeners();
  }
}
