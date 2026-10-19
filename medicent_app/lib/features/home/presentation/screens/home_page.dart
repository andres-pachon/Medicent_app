import 'package:flutter/material.dart';
import 'package:medicent_app/features/auth/presentation/providers/toma_provider.dart';
import 'package:medicent_app/features/home/presentation/screens/registrar_toma_page.dart';
import 'package:medicent_app/features/home/presentation/screens/tratamiento_page.dart';
import 'package:medicent_app/features/home/presentation/screens/editar_perfil_page.dart';
import 'package:medicent_app/features/home/presentation/screens/inventario_page.dart';
import 'package:medicent_app/features/home/presentation/screens/adherencia_page.dart';
import 'package:provider/provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import 'biomarcadores_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Color navDarkBlue = const Color(0xFF1B3B5A);
  final Color btnTeal = const Color(0xFF1E7B7D);
  final Color bgColor = const Color(0xFFF4F8FA);

  String _horaActual = '00:00';
  Map<String, dynamic>? _proximaToma;

  @override
  void initState() {
    super.initState();
    _actualizarReloj();
    _cargarDatosDashboard();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TomaProvider>(context, listen: false).cargarTomas();
    });
  }

  void _actualizarReloj() {
    final ahora = DateTime.now();
    final horas = ahora.hour.toString().padLeft(2, '0');
    final minutos = ahora.minute.toString().padLeft(2, '0');
    if (mounted) {
      setState(() {
        _horaActual = '$horas:$minutos';
      });
    }
  }

  Future<void> _cargarDatosDashboard() async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) {
      setState(() {
        _proximaToma = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    const int idPacienteActual = 1; // ID temporal de sesión para pruebas locales

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: navDarkBlue,
        elevation: 0,
        title: const Text(
          'MEDICENT',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.2),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              await authProvider.logout();
            },
            tooltip: 'Cerrar sesión',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Bienvenida y Reloj en tiempo real
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.account_circle, size: 40, color: Color(0xFF1D3B5E)),
                          const SizedBox(width: 12),
                          Text(
                            'Bienvenido, ${authProvider.nombreUsuario ?? "usuario"}',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: navDarkBlue),
                          ),
                        ],
                      ),
                      Text(
                        _horaActual,
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: navDarkBlue),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // 2. Próxima toma o aviso vacío
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Center(
                    child: Text(
                      _proximaToma != null
                          ? 'Siguiente toma: ${_proximaToma!['medicamento']}'
                          : 'No tienes tomas pendientes registradas.',
                      style: const TextStyle(fontSize: 14, color: Colors.black87),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // 3. Botones de acciones rápidas (Grid 3x2)
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 2.5,
                  children: [
                    _buildActionButton('Registrar Toma', () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const RegistrarTomaPage()),
                      );
                    }),
                    _buildActionButton('Ver Tratamiento', () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const TratamientoPage()),
                      );
                    }),
                    _buildActionButton('Biomarcadores', () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const BiomarcadoresPage()),
                      );
                    }),
                    _buildActionButton('Editar Perfil', () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const EditarPerfilPage()),
                      );
                    }),
                    _buildActionButton('Inventario', () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const InventarioPage(idPaciente: idPacienteActual),
                        ),
                      );
                    }),
                    _buildActionButton('Adherencia', () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AdherenciaPage(
                            idPaciente: idPacienteActual,
                            idTratamiento: 1,
                          ),
                        ),
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 30),

                // 4. Sección de Medicamentos hoy
                const Text(
                  'Medicamentos hoy',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Consumer<TomaProvider>(
                    builder: (context, tomaProvider, child) {
                      if (tomaProvider.isLoading) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(12.0),
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }

                      final lista = tomaProvider.tomas;

                      if (lista.isEmpty) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(12.0),
                            child: Text(
                              'No se han registrado tomas el día de hoy.',
                              style: TextStyle(color: Colors.black54),
                            ),
                          ),
                        );
                      }

                      return Column(
                        children: lista.map((toma) {
                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
                            leading: const Icon(Icons.medication, color: Color(0xFF1B3B5A), size: 32),
                            title: Text(
                              'Hora: ${toma['hora'] ?? '--'}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text('Dosis: ${toma['dosis'] ?? '--'} | Estado: ${toma['estado'] ?? ''}'),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(String title, VoidCallback onTap) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: navDarkBlue,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: onTap,
      child: Text(
        title,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        textAlign: TextAlign.center,
      ),
    );
  }
}