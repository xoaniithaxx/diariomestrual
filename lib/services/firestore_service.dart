import 'package:cloud_firestore/cloud_firestore.dart';
// Importamos el Modelo de Datos (la ruta es '../models/' porque services está al lado de models dentro de lib)
import '../models/entrada_diario.dart'; 

class FirestoreService {
  // Referencia a la colección principal en Firebase (el lugar donde se guardan las entradas)
  final CollectionReference _entradasCollection = 
      FirebaseFirestore.instance.collection('entradas');

  // C: Crear (Añadir) una nueva entrada
  Future<void> addEntrada(EntradaDiario entrada) async {
    // Usa toMap() del modelo para convertir la clase a un formato que Firebase entienda
    await _entradasCollection.add(entrada.toMap());
  }

  // R: Leer (Obtener) todas las entradas en tiempo real
  Stream<List<EntradaDiario>> getEntradas() {
    return _entradasCollection
        .orderBy('fecha', descending: true) // Ordena de más reciente a más antigua
        .snapshots() // Activa la escucha en tiempo real
        .map((snapshot) {
      // Mapea los documentos de Firebase de vuelta a objetos EntradaDiario
      return snapshot.docs.map((doc) {
        return EntradaDiario.fromFirestore(doc);
      }).toList();
    });
  }

  // U: Actualizar una entrada existente
  Future<void> updateEntrada(EntradaDiario entrada) async {
    if (entrada.id != null) {
      // Usa el ID para apuntar al documento específico y actualizarlo
      await _entradasCollection.doc(entrada.id).update(entrada.toMap());
    }
  }

  // D: Eliminar una entrada
  Future<void> deleteEntrada(String id) async {
    // Usa el ID para apuntar al documento y borrarlo
    await _entradasCollection.doc(id).delete();
  }
}