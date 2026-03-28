class AIService {
  static Future<String> enviarMensaje(
    String mensaje,
    List<String> pensamientos,
  ) async {
    await Future.delayed(Duration(seconds: 1));

    final texto = mensaje.toLowerCase();
    final contexto = pensamientos.join(" ").toLowerCase();

    // 💜 EMOCIONES DESDE EL DIARIO
    if (contexto.contains("triste") ||
        contexto.contains("mal") ||
        contexto.contains("llorar")) {
      return "He notado que hoy no ha sido un día fácil para ti 🤍 ¿quieres contarme más sobre lo que pasó?";
    }

    if (contexto.contains("feliz") ||
        contexto.contains("bien") ||
        contexto.contains("contenta")) {
      return "Se siente que hubo algo bonito en tu día ✨ ¿qué fue lo que más te hizo sentir así?";
    }

    if (contexto.contains("sola") ||
        contexto.contains("solo")) {
      return "A veces sentirse sola pesa mucho 🤍 pero estoy aquí contigo, puedes contarme lo que necesites.";
    }

    if (contexto.contains("ansiedad") ||
        contexto.contains("nerviosa")) {
      return "Respira un momento conmigo 🤍 estás haciendo lo mejor que puedes.";
    }

    // 💬 RESPUESTAS SEGÚN LO QUE ESCRIBE AHORA
    if (texto.contains("hola")) {
      return "Hola 🤍 ¿cómo te has sentido hoy?";
    }

    if (texto.contains("gracias")) {
      return "No tienes que agradecer 🤍 estoy aquí para ti.";
    }

    if (texto.contains("no se")) {
      return "Está bien no saberlo todo 🤍 a veces solo hablar ya ayuda.";
    }

    // 🎯 RESPUESTA MÁS VARIABLE
    final respuestas = [
      "Te leo 🤍 cuéntame un poco más.",
      "Estoy aquí para escucharte 💜 ¿qué sientes ahora?",
      "Lo que estás sintiendo es válido 🤍",
      "Si quieres, podemos ir paso a paso 🫶",
    ];

    respuestas.shuffle(); // 🔥 clave

    return respuestas.first;
  }
}