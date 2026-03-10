import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/producto.dart';

class ServiceProducto {
  final String _baseUrl = dotenv.env['NEXT_PUBLIC_SUPABASE_URL'] ?? '';
  final String _apiKey = dotenv.env['NEXT_PUBLIC_SUPABASE_ANON_KEY'] ?? '';

  Future<Producto> fetchProducto(String searchTerm) async {
    final url = Uri.parse(
      '$_baseUrl?title=ilike.%${searchTerm.trim()}%&is_active=eq.true&limit=1',
    );

    final resp = await http.get(
      url,
      headers: {
        'apikey': _apiKey,
        'Authorization': 'Bearer $_apiKey',
        'Content-Type': 'application/json',
      },
    );

    if (resp.statusCode == 200) {
      final List<dynamic> data = json.decode(resp.body);

      if (data.isNotEmpty) {
        return Producto.fromJson(data[0]);
      } else {
        throw Exception("No encontramos ese artículo en el catálogo.");
      }
    } else {
      throw Exception("Error de conexión con el servidor.");
    }
  }
}
