import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import '../providers/welcome_config_provider.dart';
import '../models/entrada_diario.dart';
import '../services/ai_service.dart';
import '../screens/acompanante_screen.dart';

class EntradaDiaria extends StatefulWidget {
  final DateTime fecha;

  const EntradaDiaria({super.key, required this.fecha});

  @override
  _EntradaDiariaState createState() => _EntradaDiariaState();
}

class _EntradaDiariaState extends State<EntradaDiaria> {
  late Future<List<EntradaDiario>> _futurePensamientos;

  @override
  void initState() {
    super.initState();
    _futurePensamientos = _cargarPensamientos();
  }

  Future<List<EntradaDiario>> _cargarPensamientos() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return [];

    final inicio =
        DateTime(widget.fecha.year, widget.fecha.month, widget.fecha.day);
    final fin = inicio.add(const Duration(days: 1));

    final snapshot = await FirebaseFirestore.instance
        .collection('entradas')
        .where('userId', isEqualTo: user.uid)
        .where('fecha', isGreaterThanOrEqualTo: inicio)
        .where('fecha', isLessThan: fin)
        .orderBy('fecha')
        .get();

    return snapshot.docs.map((d) => EntradaDiario.fromFirestore(d)).toList();
  }

  // 🔥 NUEVO: obtener textos para IA
  Future<List<String>> _obtenerTextos() async {
    final lista = await _cargarPensamientos();
    return lista.map((e) => e.texto).toList();
  }

  Future<void> _borrarPensamiento(String documentoId) async {
    try {
      await FirebaseFirestore.instance
          .collection('entradas')
          .doc(documentoId)
          .delete();

      setState(() {
        _futurePensamientos = _cargarPensamientos();
      });
    } catch (e) {
      print("Error al borrar el documento: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo eliminar la entrada.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final welcomeConfig = Provider.of<WelcomeConfigProvider>(context);
    final isDark = welcomeConfig.darkMode;
    final color = welcomeConfig.primaryColor;

    return Scaffold(
      backgroundColor: isDark ? Colors.black : Colors.white,
      appBar: AppBar(
        backgroundColor: color,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          "Entrada del ${DateFormat('d/M/yyyy').format(widget.fecha)}",
          style: const TextStyle(color: Colors.white),
        ),
      ),

      body: FutureBuilder<List<EntradaDiario>>(
        future: _futurePensamientos,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: color));
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Text(
                "No tienes pensamientos guardados este día ✨",
                style: TextStyle(
                  fontSize: 18,
                  color: isDark ? Colors.white70 : Colors.black87,
                ),
              ),
            );
          }

          final pensamientos = snapshot.data!;

          return ListView.builder(
            itemCount: pensamientos.length,
            itemBuilder: (_, i) {
              final p = pensamientos[i];
              final fecha = p.fecha;

              final ahora = DateTime.now();
              final esHoy = (widget.fecha.year == ahora.year &&
                  widget.fecha.month == ahora.month &&
                  widget.fecha.day == ahora.day);

              return Card(
                color: isDark ? Colors.grey[900] : Colors.white,
                margin:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: ListTile(
                  title: Text(
                    p.texto,
                    style: TextStyle(
                        color: isDark ? Colors.white : Colors.black),
                  ),
                  subtitle: Text(
                    DateFormat('HH:mm').format(fecha),
                    style: TextStyle(
                      color: isDark ? Colors.white70 : Colors.black54,
                    ),
                  ),
                  trailing: esHoy
                      ? IconButton(
                          icon: const Icon(Icons.delete_forever,
                              color: Colors.red),
                          onPressed: () {
                            _borrarPensamiento(p.id!);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content:
                                      Text('Eliminando: ${p.texto}')),
                            );
                          },
                        )
                      : null,
                ),
              );
            },
          );
        },
      ),

      // 🔥 BOTONES (IA + AGREGAR)
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: "ia",
            backgroundColor: Colors.pink,
            child: const Icon(Icons.favorite, color: Colors.white),
            onPressed: () async {
              final listaTextos = await _obtenerTextos();

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AcompananteScreen(
                    pensamientos: listaTextos,
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 10),

          FloatingActionButton(
            heroTag: "add",
            backgroundColor: color,
            child: const Icon(Icons.add, color: Colors.white),
            onPressed: () => _nuevoPensamiento(context),
          ),
        ],
      ),
    );
  }

  void _nuevoPensamiento(BuildContext context) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Nuevo pensamiento"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: "Escribe tu pensamiento...",
          ),
          maxLines: 4,
        ),
        actions: [
          TextButton(
            child: const Text("Cancelar"),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            onPressed: () async {
              final user = FirebaseAuth.instance.currentUser;
              if (user == null) return;
              if (controller.text.trim().isEmpty) {
                Navigator.pop(context);
                return;
              }

              final nuevaEntrada = EntradaDiario(
                userId: user.uid,
                texto: controller.text,
                fecha: DateTime.now(),
              );

              await FirebaseFirestore.instance
                  .collection('entradas')
                  .add(nuevaEntrada.toMap());

              setState(() {
                _futurePensamientos = _cargarPensamientos();
              });

              Navigator.pop(context);
            },
            child: const Text("Guardar"),
          ),
        ],
      ),
    );
  }
}