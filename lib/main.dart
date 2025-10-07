import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Control de Aforo Ferry',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const AforoScreen(),
    );
  }
}

class AforoScreen extends StatefulWidget {
  const AforoScreen({super.key});

  @override
  State<AforoScreen> createState() => _AforoScreenState();
}

class _AforoScreenState extends State<AforoScreen> {
  final TextEditingController _capacidadController = TextEditingController();
  final FocusNode _capacidadFocusNode = FocusNode();
  
  int _capacidadMaxima = 100;
  int _aforoActual = 0;
  final List<String> _historial = [];

  void _aplicarCapacidad() {
    final nuevaCapacidad = int.tryParse(_capacidadController.text);
    if (nuevaCapacidad != null && nuevaCapacidad > 0) {
      setState(() {
        _capacidadMaxima = nuevaCapacidad;
        if (_aforoActual > _capacidadMaxima) {
          _aforoActual = _capacidadMaxima;
        }
        _agregarAlHistorial('Capacidad cambiada a $nuevaCapacidad');
      });
      _capacidadFocusNode.unfocus();
    }
  }

  void _modificarAforo(int cantidad) {
    if (cantidad == 0) {
      setState(() {
        _aforoActual = 0;
        _agregarAlHistorial('Aforo reiniciado a 0');
      });
      return;
    }

    final nuevoAforo = _aforoActual + cantidad;
    
    if (nuevoAforo >= 0 && nuevoAforo <= _capacidadMaxima) {
      setState(() {
        _aforoActual = nuevoAforo;
        final operacion = cantidad > 0 ? 'Entraron' : 'Salieron';
        final cantidadAbs = cantidad.abs();
        _agregarAlHistorial('$operacion +$cantidadAbs → Aforo: $_aforoActual/$_capacidadMaxima');
      });
    }
  }

  void _agregarAlHistorial(String evento) {
    final timestamp = DateTime.now().toString().split('.').first;
    _historial.insert(0, '$timestamp - $evento');
    if (_historial.length > 10) {
      _historial.removeLast();
    }
  }

  Color _obtenerColorSemaforo() {
    final porcentaje = (_aforoActual / _capacidadMaxima) * 100;
    if (porcentaje < 60) return Colors.green;
    if (porcentaje < 90) return Colors.amber;
    return Colors.red;
  }

  Widget _buildSemaforo() {
    final porcentaje = (_aforoActual / _capacidadMaxima) * 100;
    Color colorVerde = porcentaje >= 60 ? Colors.green.shade100 : Colors.green;
    Color colorAmarillo = porcentaje < 60 || porcentaje >= 90 ? Colors.amber.shade100 : Colors.amber;
    Color colorRojo = porcentaje < 90 ? Colors.red.shade100 : Colors.red;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            'SEMÁFORO DE OCUPACIÓN',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _circuloSemaforo(colorVerde, 'BAJO'),
              const SizedBox(width: 10),
              _circuloSemaforo(colorAmarillo, 'MEDIO'),
              const SizedBox(width: 10),
              _circuloSemaforo(colorRojo, 'ALTO'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _circuloSemaforo(Color color, String texto) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.black38),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          texto,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    
    final double porcentaje = _capacidadMaxima > 0 
        ? _aforoActual / _capacidadMaxima 
        : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Control de Aforo – Ferry Isla Mujeres'),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                'https://images.unsplash.com/photo-1544551763-46a013bb70d5?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=1000&q=80',
                height: 150,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 150,
                  color: Colors.blue[100],
                  child: const Icon(Icons.directions_boat, size: 50, color: Colors.blue),
                ),
              ),
            ),
            const SizedBox(height: 20),

            
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _capacidadController,
                    focusNode: _capacidadFocusNode,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Capacidad máxima',
                      border: OutlineInputBorder(),
                      hintText: 'Ingrese la capacidad',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _aplicarCapacidad,
                  child: const Text('Aplicar'),
                ),
              ],
            ),
            const SizedBox(height: 20),

            
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Column(
                children: [
                  Text(
                    'Aforo: $_aforoActual / $_capacidadMaxima',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${(porcentaje * 100).toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: porcentaje, 
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation<Color>(_obtenerColorSemaforo()),
                    minHeight: 12,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 15),

            
            _buildSemaforo(),
            const SizedBox(height: 20),

            
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () => _modificarAforo(1),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('+1'),
                ),
                ElevatedButton(
                  onPressed: () => _modificarAforo(2),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('+2'),
                ),
                ElevatedButton(
                  onPressed: () => _modificarAforo(5),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('+5'),
                ),
                ElevatedButton(
                  onPressed: () => _modificarAforo(-1),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('-1'),
                ),
                ElevatedButton(
                  onPressed: () => _modificarAforo(-5),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('-5'),
                ),
                ElevatedButton(
                  onPressed: () => _modificarAforo(0),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Reiniciar'),
                ),
              ],
            ),
            const SizedBox(height: 20),

            
            const Text(
              'Historial de Eventos',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: _historial.isEmpty
                    ? const Center(
                        child: Text('No hay eventos registrados'),
                      )
                    : ListView.builder(
                        itemCount: _historial.length,
                        itemBuilder: (context, index) {
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                              padding: const EdgeInsets.all(12),
                              color: index % 2 == 0 ? Colors.grey[50] : Colors.white,
                              child: Text(_historial[index]),
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _capacidadController.dispose();
    _capacidadFocusNode.dispose();
    super.dispose();
  }
}