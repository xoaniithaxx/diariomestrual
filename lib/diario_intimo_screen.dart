import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:firebase_auth/firebase_auth.dart'; 
import 'package:cloud_firestore/cloud_firestore.dart'; 
import 'package:url_launcher/url_launcher.dart'; 

// ✅ RUTAS CORREGIDAS PARA TU ESTRUCTURA (diario_intimo_screen.dart en lib/):
import 'providers/welcome_config_provider.dart'; // lib/providers/
import 'screens/configuracion_screen.dart'; // lib/screens/
import 'screens/welcome_screen.dart'; // lib/screens/
import 'screens/entrada_dia_screen.dart'; // ✅ Archivo en el mismo nivel (lib/)


class DiarioIntimoScreen extends StatefulWidget {
  const DiarioIntimoScreen({super.key});

  @override
  State<DiarioIntimoScreen> createState() => _DiarioIntimoScreenState();
}

class _DiarioIntimoScreenState extends State<DiarioIntimoScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<DateTime, bool> diasConEntrada = {};

  final DateTime hoySinHora = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);

  @override
  void initState() {
    super.initState();
    _selectedDay = hoySinHora;
    _cargarEntradas();
  }

  // 🔥 Carga de Firebase los días que tienen al menos una entrada
  Future<void> _cargarEntradas() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final snapshot = await FirebaseFirestore.instance
        .collection('entradas')
        .where('userId', isEqualTo: user.uid)
        .get();

    final Map<DateTime, bool> entradasMap = {};
    for (var doc in snapshot.docs) {
      final data = doc.data();
      if (data != null && data.containsKey('fecha')) {
          final Timestamp timestamp = data['fecha'] as Timestamp;
          final date = timestamp.toDate();
          entradasMap[DateTime(date.year, date.month, date.day)] = true;
      }
    }

    setState(() {
      diasConEntrada = entradasMap;
    });
  }

  // 💡 Navegación a la pantalla de entradas del día
  void _navegarAEntradas(DateTime date) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => EntradaDiaria(fecha: date), 
      ),
    ).then((_) {
      _cargarEntradas(); 
    });
  }
  
  // 🚨 FUNCIÓN CRÍTICA: Llamada de emergencia (Basada en tu código que funcionaba)
  Future<void> _llamarEmergencia() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    
    final doc = await FirebaseFirestore.instance.collection('usuarios').doc(user.uid).get();
    final numero = doc.data()?['numero_confianza'];

    if (numero != null && numero.toString().isNotEmpty) {
      final Uri url = Uri(scheme: 'tel', path: numero.toString());
      if (await canLaunchUrl(url)) {
        await launchUrl(url);
      } else if (mounted) { 
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo iniciar la llamada 📞')),
        );
      }
    } else if (mounted) { 
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠️ No tienes configurado un número de emergencia'),
        ),
      );
    }
  }

  // 💡 Función auxiliar para crear la fila de referencias
  Widget _buildReferenceItem({required String icon, required Color color, required String text, required bool isDark}) {
      return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Row(
              children: [
                  Container(
                      width: 20,
                      alignment: Alignment.center,
                      child: Text(
                          icon,
                          style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.bold,
                              fontSize: 16
                          ),
                      ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                      text,
                      style: TextStyle(color: isDark ? Colors.white70 : Colors.black87),
                  ),
              ],
          ),
      );
  }


  @override
  Widget build(BuildContext context) {
    final welcomeConfig = Provider.of<WelcomeConfigProvider>(context);
    final isDark = welcomeConfig.darkMode;
    final color = welcomeConfig.primaryColor;

    return Scaffold(
      backgroundColor: isDark ? Colors.black87 : Colors.grey[50],
      appBar: AppBar(
        backgroundColor: color,
        // 💡 Flecha de salida hacia WelcomeScreen
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            // Navega a WelcomeScreen y limpia el stack
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (context) => const WelcomeScreen(), 
              ),
              (Route<dynamic> route) => false,
            );
          },
        ),
        
        // 💡 TÍTULO
        title: const Text(
          'Mi Calendario Personal', 
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ConfiguracionScreen(), 
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 📅 CALENDARIO
            Container(
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[900] : Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: isDark ? Colors.transparent : Colors.black12,
                    blurRadius: 10,
                  ),
                ],
              ),
              padding: const EdgeInsets.all(8.0),
              child: TableCalendar(
                // 💡 RESTRICCIÓN: Solo hasta el día de hoy
                lastDay: hoySinHora, 
                firstDay: DateTime.utc(2020, 1, 1),
                focusedDay: _focusedDay,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                calendarFormat: CalendarFormat.month,

                calendarStyle: CalendarStyle(
                  defaultTextStyle: TextStyle(color: isDark ? Colors.white : Colors.black),
                  todayDecoration: BoxDecoration(
                    color: Colors.transparent, 
                    shape: BoxShape.circle,
                    border: Border.all(color: color, width: 2),
                  ),
                  todayTextStyle: TextStyle(color: color),
                  selectedDecoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),

                // 💡 NAVEGACIÓN Y RESTRICCIÓN
                onDaySelected: (selectedDay, focusedDay) {
                  if (selectedDay.isAfter(hoySinHora)) {
                    return; 
                  }
                  
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                  _navegarAEntradas(selectedDay);
                },

                // 💡 BUILDERS PARA MARCADORES VISUALES ('X' y 'O')
                calendarBuilders: CalendarBuilders(
                  // X para días pasados con entrada (Suave)
                  markerBuilder: (context, date, events) {
                    final key = DateTime(date.year, date.month, date.day);
                    final esDiaActual = isSameDay(date, hoySinHora);

                    if (diasConEntrada[key] == true && !esDiaActual) {
                      return Center(
                        child: Text(
                          'X',
                          style: TextStyle(
                            // 💡 COLOR SUAVE: Opacidad 0.4 para sutilidad
                            color: Colors.red.withOpacity(0.4), 
                            fontSize: 32, 
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      );
                    }
                    return null;
                  },
                  
                  // Círculo para el Día de HOY (si no tiene entrada)
                  todayBuilder: (context, day, focusedDay) {
                    final key = DateTime(day.year, day.month, day.day);

                    if (diasConEntrada[key] != true) {
                      return Center(
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                                color: color.withOpacity(0.8),
                                shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                                day.day.toString(),
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                ),
                            ),
                          ),
                      );
                    }
                    return null;
                  },
                ),
              ),
            ),
            
            const SizedBox(height: 30),

            // 💡 SECCIÓN DE REFERENCIAS (Texto limpio)
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[900] : Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.grey.withOpacity(0.3)),
                boxShadow: [
                  BoxShadow(
                    color: isDark ? Colors.transparent : Colors.black12,
                    blurRadius: 5,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Referencias:",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  const SizedBox(height: 10),
                  
                  _buildReferenceItem(
                    icon: 'X',
                    color: Colors.red, 
                    text: "Comentarios Realizados", 
                    isDark: isDark,
                  ),
                  
                  _buildReferenceItem(
                    icon: 'O',
                    color: color, 
                    text: "Día Actual", 
                    isDark: isDark,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      // 🚨 BOTÓN DE EMERGENCIA (Usa el código funcional)
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.redAccent,
        onPressed: _llamarEmergencia,
        child: const Icon(Icons.warning, color: Colors.white),
      ),
    );
  }
}