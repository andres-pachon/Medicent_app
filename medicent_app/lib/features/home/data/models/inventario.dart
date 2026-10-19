class Inventario {
  final int idInventario;
  final int idPaciente;
  final int idMedicamento;
  final String? nombreMedicamento;
  final int cantidadActual;
  final String? fechaVencimientoLote;
  final int alertaStockMinimo;
  final bool esBajoStock;

  Inventario({
    required this.idInventario,
    required this.idPaciente,
    required this.idMedicamento,
    this.nombreMedicamento,
    required this.cantidadActual,
    this.fechaVencimientoLote,
    required this.alertaStockMinimo,
    required this.esBajoStock,
  });

  factory Inventario.fromJson(Map<String, dynamic> json) {
    return Inventario(
      idInventario: json['id_inventario'] as int,
      idPaciente: json['id_paciente'] as int,
      idMedicamento: json['id_medicamento'] as int,
      nombreMedicamento: json['nombre_medicamento'] as String?,
      cantidadActual: json['cantidad_actual'] as int,
      fechaVencimientoLote: json['fecha_vencimiento_lote'] as String?,
      alertaStockMinimo: json['alerta_stock_minimo'] as int? ?? 5,
      esBajoStock: json['es_bajo_stock'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_inventario': idInventario,
      'id_paciente': idPaciente,
      'id_medicamento': idMedicamento,
      'nombre_medicamento': nombreMedicamento,
      'cantidad_actual': cantidadActual,
      'fecha_vencimiento_lote': fechaVencimientoLote,
      'alerta_stock_minimo': alertaStockMinimo,
      'es_bajo_stock': esBajoStock,
    };
  }
}