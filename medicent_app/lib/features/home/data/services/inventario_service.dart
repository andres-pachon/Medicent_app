import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/inventario.dart';

class InventarioService {
  final String baseUrl;

  InventarioService({this.baseUrl = 'http://127.0.0.1:5000/api/inventario'});

  Future<List<Inventario>> getInventarioPorPaciente(int idPaciente) async {
    final response = await http.get(Uri.parse('$baseUrl/$idPaciente'));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Inventario.fromJson(json)).toList();
    } else {
      throw Exception('Error al obtener el inventario: ${response.statusCode}');
    }
  }

  Future<Inventario> recargarStock({
    required int idPaciente,
    required int idMedicamento,
    required int cantidad,
    String? fechaVencimiento,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/recargar'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'id_paciente': idPaciente,
        'id_medicamento': idMedicamento,
        'cantidad': cantidad,
        if (fechaVencimiento != null) 'fecha_vencimiento': fechaVencimiento,
      }),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      return Inventario.fromJson(data['inventario']);
    } else {
      final err = jsonDecode(response.body);
      throw Exception(err['error'] ?? 'Error al recargar stock');
    }
  }
}