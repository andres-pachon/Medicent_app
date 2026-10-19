import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../../../auth/presentation/providers/inventario_provider.dart';
import '../../data/models/inventario.dart';

class InventarioPage extends StatefulWidget {
  final int idPaciente;

  const InventarioPage({super.key, required this.idPaciente});

  @override
  State<InventarioPage> createState() => _InventarioPageState();
}

class _InventarioPageState extends State<InventarioPage> {
  List<Map<String, dynamic>> _listaMedicamentos = [];
  bool _cargandoMedicamentos = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InventarioProvider>().cargarInventario(widget.idPaciente);
      _cargarCatalogoMedicamentos();
    });
  }

  Future<void> _cargarCatalogoMedicamentos() async {
    setState(() => _cargandoMedicamentos = true);
    try {
      final response = await http.get(Uri.parse('http://127.0.0.1:5000/api/medicamentos'));
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        setState(() {
          _listaMedicamentos = data.map((item) {
            return {
              'id': item['idMedicamento'] ?? item['id'] ?? 1,
              'nombre': item['nombreMedicamento'] ?? item['nombre'] ?? 'Medicamento',
            };
          }).toList();
        });
      }
    } catch (_) {
      // Si falla la petición de catálogo, se mantendrán los medicamentos del inventario actual
    } finally {
      if (mounted) setState(() => _cargandoMedicamentos = false);
    }
  }

  void _mostrarDialogoRecarga(BuildContext context, {int? idMedicamentoPreseleccionado}) {
    // Si no cargó del catálogo, usamos los que ya están en el inventario
    final inventarioActual = context.read<InventarioProvider>().inventario;
    final List<Map<String, dynamic>> opciones = _listaMedicamentos.isNotEmpty
        ? _listaMedicamentos
        : inventarioActual.map((i) => {
            'id': i.idMedicamento,
            'nombre': i.nombreMedicamento ?? 'Medicamento #${i.idMedicamento}'
          }).toList();

    int? selectedId = idMedicamentoPreseleccionado ?? (opciones.isNotEmpty ? opciones.first['id'] as int : 1);
    final cantController = TextEditingController();
    final fechaController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Recargar Medicamento'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Selecciona el medicamento:', style: TextStyle(fontSize: 13, color: Colors.grey)),
                const SizedBox(height: 6),
                if (opciones.isNotEmpty)
                  DropdownButtonFormField<int>(
                    value: selectedId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    items: opciones.map((med) {
                      return DropdownMenuItem<int>(
                        value: med['id'] as int,
                        child: Text(med['nombre'].toString()),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() => selectedId = val);
                      }
                    },
                  )
                else
                  TextField(
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'ID Medicamento'),
                    onChanged: (val) => selectedId = int.tryParse(val) ?? 1,
                  ),
                const SizedBox(height: 16),
                TextField(
                  controller: cantController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Cantidad a ingresar',
                    hintText: 'Ej. 30',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: fechaController,
                  decoration: const InputDecoration(
                    labelText: 'Vencimiento (YYYY-MM-DD)',
                    hintText: 'Opcional (Ej. 2027-12-31)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                final cant = int.tryParse(cantController.text.trim());

                if (selectedId == null || cant == null || cant <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Ingresa una cantidad válida')),
                  );
                  return;
                }

                Navigator.pop(dialogCtx);
                final success = await context.read<InventarioProvider>().recargarMedicamento(
                  idPaciente: widget.idPaciente,
                  idMedicamento: selectedId!,
                  cantidad: cant,
                  fechaVencimiento: fechaController.text.trim().isNotEmpty ? fechaController.text.trim() : null,
                );

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        success ? 'Stock actualizado exitosamente' : 'Error al actualizar stock',
                      ),
                      backgroundColor: success ? Colors.green : Colors.red,
                    ),
                  );
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventario de Medicamentos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<InventarioProvider>().cargarInventario(widget.idPaciente);
              _cargarCatalogoMedicamentos();
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarDialogoRecarga(context),
        icon: const Icon(Icons.add),
        label: const Text('Recargar'),
      ),
      body: Consumer<InventarioProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Error: ${provider.errorMessage}',
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (provider.inventario.isEmpty) {
            return const Center(
              child: Text(
                'No hay medicamentos registrados en el inventario.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            itemCount: provider.inventario.length,
            itemBuilder: (context, index) {
              final item = provider.inventario[index];
              return _buildCardInventario(context, item);
            },
          );
        },
      ),
    );
  }

  Widget _buildCardInventario(BuildContext context, Inventario item) {
    final bool esBajo = item.esBajoStock;
    final String titulo = item.nombreMedicamento ?? 'Medicamento #${item.idMedicamento}';

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: esBajo ? Colors.red.shade400 : Colors.grey.shade300,
          width: esBajo ? 1.5 : 1,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: esBajo ? Colors.red.shade50 : Colors.blue.shade50,
          child: Icon(
            Icons.medication,
            color: esBajo ? Colors.red : Colors.blue,
          ),
        ),
        title: Text(
          titulo,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('Stock disponible: ${item.cantidadActual} unidades'),
            if (item.fechaVencimientoLote != null)
              Text(
                'Vence: ${item.fechaVencimientoLote}',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            if (esBajo)
              Container(
                margin: const EdgeInsets.only(top: 6),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  '¡Alerta: Stock Bajo!',
                  style: TextStyle(color: Colors.red, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.add_circle_outline, color: Colors.blue),
          onPressed: () => _mostrarDialogoRecarga(context, idMedicamentoPreseleccionado: item.idMedicamento),
        ),
      ),
    );
  }
}