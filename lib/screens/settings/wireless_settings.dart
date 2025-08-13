import 'package:flutter/material.dart';

class WirelessSettingsScreen extends StatelessWidget {
  const WirelessSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Wireless Settings'),
          bottom: const TabBar(
            tabs: [
              Tab(text: '2.4 GHz'),
              Tab(text: '5 GHz'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildBandSettings('2.4 GHz'),
            _buildBandSettings('5 GHz'),
          ],
        ),
      ),
    );
  }

  Widget _buildBandSettings(String band) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SwitchListTile(
          title: const Text('Enable Wireless'),
          value: true,
          onChanged: (bool value) {},
        ),
        TextFormField(
          initialValue: 'MyHomeWiFi_${band.split(' ')[0]}',
          decoration: InputDecoration(
            labelText: 'Network Name (SSID)',
            suffixIcon: IconButton(
              icon: const Icon(Icons.visibility),
              onPressed: () {},
            ),
          ),
        ),
        DropdownButtonFormField<String>(
          value: 'WPA2-PSK',
          decoration: const InputDecoration(labelText: 'Security Mode'),
          items: ['WPA2-PSK', 'WPA3-PSK', 'Open'].map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(value),
            );
          }).toList(),
          onChanged: (String? newValue) {},
        ),
        TextFormField(
          initialValue: 'SecurePassword123',
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Password'),
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: () {},
          child: const Text('Save Settings'),
        ),
      ],
    );
  }
}