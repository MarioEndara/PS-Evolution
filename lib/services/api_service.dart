import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String _apiKey = String.fromEnvironment('RAWG_KEY');
  static const String _baseUrl = 'https://api.rawg.io/api';

  /// Busca un juego por nombre en RAWG.
  /// Devuelve un mapa con nombre, imagen, genero o null si no hay resultados.
  static Future<Map<String, dynamic>?> buscarJuego(String query) async {
    if (_apiKey.isEmpty) {
      throw Exception('Falta RAWG_KEY. Ejecuta con --dart-define=RAWG_KEY=tu_clave');
    }
    final uri = Uri.parse(
        '$_baseUrl/games?key=$_apiKey&search=${Uri.encodeComponent(query)}&page_size=1');
    final resp = await http.get(uri).timeout(const Duration(seconds: 10));
    if (resp.statusCode != 200) {
      throw Exception('Error de red: ${resp.statusCode}');
    }
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    final results = data['results'] as List?;
    if (results == null || results.isEmpty) return null;
    final g = results.first as Map<String, dynamic>;
    return {
      'nombre': g['name'],
      'imagen': g['background_image'],
      'genero': (g['genres'] as List?)?.isNotEmpty == true
          ? g['genres'][0]['name']
          : null,
    };
  }
}