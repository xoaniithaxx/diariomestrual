import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/welcome_config_provider.dart';

class ConfiguracionBienvenidaScreen extends StatefulWidget {
  const ConfiguracionBienvenidaScreen({super.key});

  @override
  State<ConfiguracionBienvenidaScreen> createState() => _ConfiguracionBienvenidaScreenState();
}

class _ConfiguracionBienvenidaScreenState extends State<ConfiguracionBienvenidaScreen> {
  final TextEditingController _titleController = TextEditingController();

  @override
  void initState() {
    super.initState();

    // Cargar una sola vez el título guardado
    Future.delayed(Duration.zero, () {
      final provider = Provider.of<WelcomeConfigProvider>(context, listen: false);
      _titleController.text = provider.appTitle;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<WelcomeConfigProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Personalizar Aplicación.'),
        backgroundColor: provider.primaryColor,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            const Text(
              '🎨 Color principal',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            Wrap(
              spacing: 10,
              children: [
                _colorOption(context, provider, Colors.pink.shade400),
                _colorOption(context, provider, Colors.blue.shade400),
                _colorOption(context, provider, Colors.green.shade400),
                _colorOption(context, provider, Colors.purple.shade400),
                _colorOption(context, provider, Colors.orange.shade400),
              ],
            ),

            const SizedBox(height: 30),

            const Text(
              '🌙 Modo oscuro',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SwitchListTile(
              title: const Text('Activar modo oscuro'),
              value: provider.darkMode,
              onChanged: provider.toggleDarkMode,
            ),

            const SizedBox(height: 30),

            const Text(
              '🪄 Nombre visible de la app',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                hintText: 'Ej: Mi agenda personal, Diario emocional...',
              ),
              onChanged: provider.updateTitle,
            ),

            const SizedBox(height: 30),

            const Text(
              '🌸 Ícono principal',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                Icons.local_florist,
                Icons.favorite,
                Icons.self_improvement,
                Icons.female,
                Icons.water_drop,
                Icons.wb_sunny,
                Icons.nightlight_round,
                Icons.spa,
                Icons.eco,
                Icons.calendar_today,
                Icons.star,
                Icons.pets,
                Icons.bolt,
                Icons.healing,
              ].map((icon) {
                final isSelected = provider.iconData == icon;

                return GestureDetector(
                  onTap: () => provider.updateIcon(icon),
                  child: CircleAvatar(
                    radius: 24,
                    backgroundColor:
                        isSelected ? provider.primaryColor : Colors.grey.shade200,
                    child: Icon(
                      icon,
                      color: isSelected ? Colors.white : Colors.black87,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _colorOption(BuildContext context, WelcomeConfigProvider provider, Color color) {
    return GestureDetector(
      onTap: () => provider.updateColor(color),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color,
          border: Border.all(
            color: provider.primaryColor == color ? Colors.black : Colors.transparent,
            width: 2,
          ),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

