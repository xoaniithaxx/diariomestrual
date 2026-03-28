import 'package:cloud_firestore/cloud_firestore.dart';

class EntradaDiario {
  final String? id;      // ID único del documento (opcional)
  final String userId;    // ID del usuario propietario
  final DateTime fecha;    // Fecha de la entrada
  final String texto;      // Contenido del diario
  final String? sintomas;  // Síntomas (opcional)

  EntradaDiario({
    this.id,
    required this.userId,
    required this.fecha,
    required this.texto,
    this.sintomas,
  });

  /// Convierte el objeto a un Map para Firestore
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      // Se asegura que la fecha se guarde como un Timestamp de Firestore
      'fecha': Timestamp.fromDate(fecha), 
      'texto': texto,
      'sintomas': sintomas,
      // 💡 Se mantiene el campo 'creadoEn' para auditoría.
      'creadoEn': FieldValue.serverTimestamp(),
    };
  }

  /// Crea objeto desde un DocumentSnapshot de Firestore
  factory EntradaDiario.fromFirestore(DocumentSnapshot doc) {
    // Es una buena práctica usar 'final data = doc.data() as Map<String, dynamic>;'
    // para manejar los datos del documento de forma segura.
    final data = doc.data() as Map<String, dynamic>;

    // ⚠️ Nota: Usar '??' para campos que son obligatorios en Dart
    // pero pueden faltar en Firebase (si se borraron o guardaron mal)
    // ayuda a prevenir errores de tiempo de ejecución.

    // 💡 Asegúrate de que 'fecha' se convierta correctamente de Timestamp a DateTime.
    final Timestamp fechaTimestamp = data['fecha'] as Timestamp;
    
    return EntradaDiario(
      id: doc.id,
      userId: data['userId'] ?? '',
      fecha: fechaTimestamp.toDate(),
      texto: data['texto'] ?? 'Entrada sin texto',
      sintomas: data['sintomas'],
    );
  }
}
