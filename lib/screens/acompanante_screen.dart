import 'package:flutter/material.dart';
import '../services/ai_service.dart';

class AcompananteScreen extends StatefulWidget {
  final List<String> pensamientos;

  const AcompananteScreen({
    super.key,
    required this.pensamientos,
  });

  @override
  State<AcompananteScreen> createState() => _AcompananteScreenState();
}

class _AcompananteScreenState extends State<AcompananteScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, String>> mensajes = [];
  bool cargando = false;

  void enviar() async {
    if (_controller.text.trim().isEmpty) return;

    final texto = _controller.text;

    setState(() {
      mensajes.add({"rol": "usuario", "texto": texto});
      cargando = true;
    });

    _controller.clear();

    // 🔥 AQUÍ ESTÁ EL CAMBIO IMPORTANTE
    final respuesta = await AIService.enviarMensaje(
      texto,
      widget.pensamientos,
    );

    setState(() {
      mensajes.add({"rol": "ia", "texto": respuesta});
      cargando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tu Acompañante 🤍")),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: mensajes.length,
              itemBuilder: (_, i) {
                final m = mensajes[i];
                final esUsuario = m["rol"] == "usuario";

                return Align(
                  alignment: esUsuario
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    padding: const EdgeInsets.all(12),
                    color: esUsuario ? Colors.blue : Colors.grey[300],
                    child: Text(m["texto"] ?? ""),
                  ),
                );
              },
            ),
          ),
          if (cargando) const CircularProgressIndicator(),
          Row(
            children: [
              Expanded(
                child: TextField(controller: _controller),
              ),
              IconButton(
                icon: const Icon(Icons.send),
                onPressed: enviar,
              )
            ],
          )
        ],
      ),
    );
  }
}