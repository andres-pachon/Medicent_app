import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../auth/presentation/providers/adherencia_provider.dart';

class AdherenciaPage extends StatefulWidget {
  final int idPaciente;
  final int idTratamiento;

  const AdherenciaPage({
    super.key,
    required this.idPaciente,
    required this.idTratamiento,
  });

  @override
  State<AdherenciaPage> createState() => _AdherenciaPageState();
}

class _AdherenciaPageState extends State<AdherenciaPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdherenciaProvider>().obtenerUltimoReporte(widget.idPaciente);
    });
  }

  void _mostrarModalGenerarReporte(BuildContext context) {
    final inicioController = TextEditingController(
      text: DateTime.now().subtract(const Duration(days: 7)).toIso8601String().substring(0, 10),
    );
    final finController = TextEditingController(
      text: DateTime.now().toIso8601String().substring(0, 10),
    );

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Generar Adherencia'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: inicioController,
              decoration: const InputDecoration(labelText: 'Fecha Inicio (YYYY-MM-DD)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: finController,
              decoration: const InputDecoration(labelText: 'Fecha Fin (YYYY-MM-DD)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogCtx);
              final ok = await context.read<AdherenciaProvider>().generarReporteTratamiento(
                idTratamiento: widget.idTratamiento,
                fechaInicio: inicioController.text.trim(),
                fechaFin: finController.text.trim(),
              );

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(ok ? 'Reporte generado' : 'Error al generar reporte'),
                    backgroundColor: ok ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            child: const Text('Calcular'),
          ),
        ],
      ),
    );
  }

  Color _colorPorcentaje(double pct) {
    if (pct >= 80) return Colors.green;
    if (pct >= 50) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Adherencia al Tratamiento'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calculate_outlined),
            onPressed: () => _mostrarModalGenerarReporte(context),
          ),
        ],
      ),
      body: Consumer<AdherenciaProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null) {
            return Center(
              child: Text(
                'Error: ${provider.errorMessage}',
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          final reporte = provider.ultimoReporte;
          if (reporte == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.bar_chart, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('No hay métricas de adherencia registradas.'),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () => _mostrarModalGenerarReporte(context),
                    icon: const Icon(Icons.add_chart),
                    label: const Text('Generar Primer Reporte'),
                  ),
                ],
              ),
            );
          }

          final pct = reporte.porcentaje;
          final color = _colorPorcentaje(pct);

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                    child: Column(
                      children: [
                        const Text(
                          'Cumplimiento del Periodo',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${reporte.periodoInicio} al ${reporte.periodoFin}',
                          style: const TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 24),
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 140,
                              height: 140,
                              child: CircularProgressIndicator(
                                value: (pct / 100).clamp(0.0, 1.0),
                                strokeWidth: 12,
                                backgroundColor: Colors.grey.shade200,
                                valueColor: AlwaysStoppedAnimation<Color>(color),
                              ),
                            ),
                            Text(
                              '${pct.toStringAsFixed(1)}%',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: color,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildMetricaItem('Programadas', '${reporte.totalProgramadas}', Colors.black87),
                            _buildMetricaItem('Realizadas', '${reporte.totalRealizadas}', color),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (reporte.observaciones != null)
                  Card(
                    color: Colors.grey.shade50,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: const Icon(Icons.info_outline, color: Colors.blueGrey),
                      title: const Text('Observación Médica', style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(reporte.observaciones!),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMetricaItem(String label, String valor, Color valorColor) {
    return Column(
      children: [
        Text(valor, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: valorColor)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
      ],
    );
  }
}