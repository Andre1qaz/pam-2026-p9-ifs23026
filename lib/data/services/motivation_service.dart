import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/constants/api_constants.dart';
import '../models/motivation_model.dart';

/// Service layer untuk komunikasi dengan Flask API backend.
/// Semua operasi bersifat static agar mudah dipanggil dari Provider.
class MotivationService {
  // ── GET /motivations ──────────────────────────────────────────────
  /// Mengambil daftar motivasi dengan pagination.
  /// Mengembalikan Map berisi 'data', 'page', 'total', dll.
  static Future<Map<String, dynamic>> getMotivations(int page) async {
    final uri = Uri.parse(
      '${ApiConstants.motivations}?page=$page&per_page=10',
    );

    final response = await http.get(uri).timeout(
          const Duration(seconds: 15),
        );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception(
          'Gagal memuat motivasi. Status: ${response.statusCode}');
    }
  }

  // ── POST /motivations/generate ────────────────────────────────────
  /// Mengirim request generate ke AI melalui backend Flask.
  /// [theme] adalah tema motivasi, [total] adalah jumlah (maks 10).
  static Future<List<Motivation>> generateMotivations(
      String theme, int total) async {
    final uri = Uri.parse(ApiConstants.generate);

    final response = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'theme': theme, 'total': total}),
        )
        .timeout(const Duration(seconds: 60));

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      // Response generate hanya mengembalikan list string, bukan objek
      // lengkap. Kita fetch ulang setelah generate berhasil.
      // Return empty list; provider akan fetch ulang.
      return [];
    } else {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final errorMsg = body['error'] ?? 'Generate gagal';
      throw Exception(errorMsg);
    }
  }
}
