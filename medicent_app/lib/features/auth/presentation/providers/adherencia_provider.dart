import 'package:flutter/material.dart';
import '../../../home/data/models/adherencia.dart';
import '../../../home/data/services/adherencia_service.dart';

class AdherenciaProvider with ChangeNotifier {
  final AdherenciaService _service = AdherenciaService();

  List<Adherencia> _historial = [];
  Adherencia? _ultimoReporte;
  bool _isLoading = false;
  String? _errorMessage;

  List<Adherencia> get historial => _historial;
  Adherencia? get ultimoReporte => _ultimoReporte;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> obtenerUltimoReporte(int idPaciente) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _ultimoReporte = await _service.getUltimoReportePaciente(idPaciente);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> generarReporteTratamiento({
    required int idTratamiento,
    required String fechaInicio,
    required String fechaFin,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final nuevo = await _service.generarReporte(
        idTratamiento: idTratamiento,
        fechaInicio: fechaInicio,
        fechaFin: fechaFin,
      );
      _ultimoReporte = nuevo;
      _historial.insert(0, nuevo);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> cargarHistorial(int idTratamiento) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _historial = await _service.getHistorialPorTratamiento(idTratamiento);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}