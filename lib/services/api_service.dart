import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String _baseUrl = 'https://www.cheapshark.com/api/1.0';

  /// Busca un juego por nombre en CheapShark (sin API key).
  static Future<Map<String, dynamic>?> buscarJuego(String query) async {
    final uri = Uri.parse(
        '$_baseUrl/games?title=${Uri.encodeComponent(query)}');
    final resp = await http.get(
      uri,
      headers: {
        'User-Agent': 'PSEvolution/1.0 (mario@example.com)',
      },
    ).timeout(const Duration(seconds: 10));

    if (resp.statusCode != 200) {
      throw Exception('Error de red: ${resp.statusCode}');
    }

    final data = jsonDecode(resp.body) as List;
    if (data.isEmpty) return null;

    final g = data.first as Map<String, dynamic>;
    return {
      'nombre': g['external'] ?? g['internal'] ?? query,
      'imagen': g['thumb'],
      'precio': g['cheapest']?.toString(),
    };
  }
}