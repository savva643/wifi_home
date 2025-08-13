import 'package:flutter/material.dart';

class ModuleSystemUi extends StatelessWidget {
  final List<Map<String, dynamic>> elements;
  final Function(Map<String, dynamic>) onSave;

  const ModuleSystemUi({
    super.key,
    required this.elements,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> settings = {};

    return Column(
      children: [
        ...elements.map((element) {
          switch (element['type']) {
            case 'switch':
              return SwitchListTile(
                title: Text(element['label']),
                value: settings[element['key']] ?? element['default'] ?? false,
                onChanged: (v) => settings[element['key']] = v,
              );
            case 'slider':
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(element['label']),
                  Slider(
                    value: settings[element['key']] ?? element['default'] ?? 0.5,
                    min: element['min']?.toDouble() ?? 0.0,
                    max: element['max']?.toDouble() ?? 1.0,
                    onChanged: (v) => settings[element['key']] = v,
                  ),
                ],
              );
            default:
              return const SizedBox();
          }
        }),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () => onSave(settings),
          child: const Text('Save Settings'),
        ),
      ],
    );
  }
}