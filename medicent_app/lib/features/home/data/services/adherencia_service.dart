import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/adherencia.dart';

class AdherenciaService {
  final String baseUrl;

  AdherenciaService({this.baseUrl = 'http://127.0.0.1:5000/api/adherencia'});

  Future<Adherencia> generarReporte({
    required int idTratamiento,
    required String fechaInicio,
    required String fechaFin,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/generar'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'idTratamiento': idTratamiento,
        'fechaInicio': fechaInicio,
        'fechaFin': fechaFin,
      }),
    );

    if (response.statusCode == 201) {
      return Adherencia.fromJson(jsonDecode(response.body));
    } else {
      final err = jsonDecode(response.body);
      throw Exception(err['error'] ?? 'Error al generar adherencia');
    }
  }

  Future<List<Adherencia>> getHistorialPorTratamiento(int idTratamiento) async {
    final response = await http.get(Uri.parse('$baseUrl/tratamiento/$idTratamiento'));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Adherencia.fromJson(json)).toList();
    } else {
      throw Exception('Error al obtener el historial de adherencia: ${response.statusCode}');
    }
  }

  Future<Adherencia?> getUltimoReportePaciente(int idPaciente) async {
    final response = await http.get(Uri.parse('$baseUrl/paciente/$idPaciente/ultimo'));

    if (response.statusCode == 200) {
      return Adherencia.fromJson(jsonDecode(response.body));
    } else if (response.statusCode == 404) {
      return null;
    } else {
      throw Exception('Error al consultar reporte del paciente');
    }
  }
}