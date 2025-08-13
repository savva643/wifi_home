import 'package:flutter/material.dart';

class SystemSettingsScreen extends StatelessWidget {
  const SystemSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('System Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSettingSwitch(
            'Automatic Updates',
            'Check and install updates automatically',
            true,
          ),
          _buildSettingSwitch(
            'NTP Time Sync',
            'Synchronize time with internet servers',
            true,
          ),
          _buildTimeZoneDropdown(),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => _checkForUpdates(context),
            child: const Text('Check for Firmware Updates'),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingSwitch(String title, String subtitle, bool value) {
    return SwitchListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      value: value,
      onChanged: (bool newValue) {},
    );
  }

  Widget _buildTimeZoneDropdown() {
    return ListTile(
      title: const Text('Time Zone'),
      subtitle: const Text('(UTC+03:00) Moscow, St. Petersburg'),
      trailing: DropdownButton<String>(
        value: 'Europe/Moscow',
        items: const [
          DropdownMenuItem(value: 'Europe/Moscow', child: Text('Moscow')),
          DropdownMenuItem(value: 'Europe/London', child: Text('London')),
        ],
        onChanged: (String? newValue) {},
      ),
    );
  }

  void _checkForUpdates(BuildContext context) {
    // Логика проверки обновлений
  }
}