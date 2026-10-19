import 'package:flutter/material.dart';
import '../../../home/data/models/inventario.dart';
import '../../../home/data/services/inventario_service.dart';

class InventarioProvider with ChangeNotifier {
  final InventarioService _service = InventarioService();

  List<Inventario> _inventario = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Inventario> get inventario => _inventario;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> cargarInventario(int idPaciente) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _inventario = await _service.getInventarioPorPaciente(idPaciente);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> recargarMedicamento({
    required int idPaciente,
    required int idMedicamento,
    required int cantidad,
    String? fechaVencimiento,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final nuevoItem = await _service.recargarStock(
        idPaciente: idPaciente,
        idMedicamento: idMedicamento,
        cantidad: cantidad,
        fechaVencimiento: fechaVencimiento,
      );

      final index = _inventario.indexWhere(
        (i) => i.idMedicamento == idMedicamento && i.idPaciente == idPaciente,
      );

      if (index >= 0) {
        _inventario[index] = nuevoItem;
      } else {
        _inventario.add(nuevoItem);
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}