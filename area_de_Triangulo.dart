import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Área de Triángulo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      home: const AreaTrianguloPage(),
    );
  }
}

class AreaTrianguloPage extends StatefulWidget {
  const AreaTrianguloPage({super.key});

  @override
  State<AreaTrianguloPage> createState() => _AreaTrianguloPageState();
}

class _AreaTrianguloPageState extends State<AreaTrianguloPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _baseCtrl = TextEditingController();
  final TextEditingController _alturaCtrl = TextEditingController();

  final ValueNotifier<String> _resultado = ValueNotifier<String>('');
  final ValueNotifier<double> _valorArea = ValueNotifier<double>(0);

  late AnimationController _iconAnim;

  @override
  void initState() {
    super.initState();
    _iconAnim =
        AnimationController(vsync: this, duration: const Duration(seconds: 1))
          ..repeat();
  }

  void _calcularArea() {
    final String baseTxt = _baseCtrl.text.replaceAll(',', '.').trim();
    final String alturaTxt = _alturaCtrl.text.replaceAll(',', '.').trim();

    final double? base = double.tryParse(baseTxt);
    final double? altura = double.tryParse(alturaTxt);

    if (base == null || altura == null || base <= 0 || altura <= 0) {
      _resultado.value = '⚠️ Datos inválidos. Ej: Base 10.5 • Altura 6.2';
      _valorArea.value = 0;
      return;
    }

    final double area = (base * altura) / 2;
    _resultado.value = 'Área: ${area.toStringAsFixed(2)} unidades²';
    _valorArea.value = area;
  }

  @override
  void dispose() {
    _baseCtrl.dispose();
    _alturaCtrl.dispose();
    _resultado.dispose();
    _valorArea.dispose();
    _iconAnim.dispose();
    super.dispose();
  }

  Color _colorPorArea(double area) {
    if (area == 0) return Colors.grey;
    if (area < 20) return Colors.blueAccent;
    if (area < 50) return Colors.green;
    if (area < 100) return Colors.orange;
    return Colors.redAccent;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color.fromARGB(255, 218, 171, 41), Color(0xFF80CBC4)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.change_history, size: 100, color: Colors.white),
                const SizedBox(height: 10),
                Text(
                  'Calculadora de Área de un Triángulo',
                  textAlign: TextAlign.center,
                  style: textTheme.titleMedium?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 30),

                _buildTextField(_baseCtrl, 'Base', Icons.horizontal_rule),
                const SizedBox(height: 12),
                _buildTextField(_alturaCtrl, 'Altura', Icons.height),
                const SizedBox(height: 20),

                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Color.fromARGB(255, 72, 218, 43),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _calcularArea,
                  icon: const Icon(Icons.calculate, color: Colors.white),
                  label: const Text(
                    'Calcular Área',
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 30),

                ValueListenableBuilder<String>(
                  valueListenable: _resultado,
                  builder: (context, texto, _) {
                    return ValueListenableBuilder<double>(
                      valueListenable: _valorArea,
                      builder: (context, area, _) {
                        final color = _colorPorArea(area);
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: color.withOpacity(0.5),
                                blurRadius: 12,
                                offset: const Offset(0, 6),
                              )
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              RotationTransition(
                                turns: _iconAnim,
                                child: Icon(Icons.change_history,
                                    size: 50, color: color),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                texto.isEmpty ? '—' : texto,
                                textAlign: TextAlign.center,
                                style: textTheme.titleMedium?.copyWith(
                                  color: color,
                                  fontSize: 24,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: 20),

                Text(
                  'Fórmula:  Área = (base × altura) / 2',
                  style: textTheme.labelLarge?.copyWith(color: Colors.white70),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9\.,]')),
      ],
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white),
        filled: true,
        fillColor: Colors.white.withOpacity(0.2),
        prefixIcon: Icon(icon, color: Colors.white),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white, width: 2),
        ),
      ),
    );
  }
}
