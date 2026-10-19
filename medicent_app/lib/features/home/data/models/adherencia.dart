class Adherencia {
  final int idAdherencia;
  final int idPaciente;
  final int idTratamiento;
  final String? fechaGeneracion;
  final String periodoInicio;
  final String periodoFin;
  final int totalProgramadas;
  final int totalRealizadas;
  final double porcentaje;
  final String? observaciones;

  Adherencia({
    required this.idAdherencia,
    required this.idPaciente,
    required this.idTratamiento,
    this.fechaGeneracion,
    required this.periodoInicio,
    required this.periodoFin,
    required this.totalProgramadas,
    required this.totalRealizadas,
    required this.porcentaje,
    this.observaciones,
  });

  factory Adherencia.fromJson(Map<String, dynamic> json) {
    return Adherencia(
      idAdherencia: json['idAdherencia'] as int,
      idPaciente: json['idPaciente'] as int,
      idTratamiento: json['idTratamiento'] as int,
      fechaGeneracion: json['fechaGeneracion'] as String?,
      periodoInicio: json['periodoInicio'] as String,
      periodoFin: json['periodoFin'] as String,
      totalProgramadas: json['totalProgramadas'] as int,
      totalRealizadas: json['totalRealizadas'] as int,
      porcentaje: (json['porcentaje'] as num).toDouble(),
      observaciones: json['observaciones'] as String?,
    );
  }
}