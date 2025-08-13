import 'package:flutter/material.dart';

class NetworkSettingsScreen extends StatelessWidget {
  const NetworkSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Network Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildIpSettings(),
          const Divider(),
          _buildDnsSettings(),
          const Divider(),
          _buildPortForwarding(),
        ],
      ),
    );
  }

  Widget _buildIpSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('LAN IP Settings', style: TextStyle(fontWeight: FontWeight.bold)),
        TextFormField(
          initialValue: '192.168.0.1',
          decoration: const InputDecoration(labelText: 'IP Address'),
        ),
        TextFormField(
          initialValue: '255.255.255.0',
          decoration: const InputDecoration(labelText: 'Subnet Mask'),
        ),
      ],
    );
  }

  Widget _buildDnsSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('DNS Settings', style: TextStyle(fontWeight: FontWeight.bold)),
        SwitchListTile(
          title: const Text('Automatic DNS'),
          value: true,
          onChanged: (bool value) {},
        ),
        TextFormField(
          initialValue: '8.8.8.8',
          decoration: const InputDecoration(labelText: 'Primary DNS'),
          enabled: false,
        ),
        TextFormField(
          initialValue: '8.8.4.4',
          decoration: const InputDecoration(labelText: 'Secondary DNS'),
          enabled: false,
        ),
      ],
    );
  }

  Widget _buildPortForwarding() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Port Forwarding', style: TextStyle(fontWeight: FontWeight.bold)),
        const Text('No rules configured', style: TextStyle(color: Colors.grey)),
        TextButton(
          onPressed: () {},
          child: const Text('Add Port Forwarding Rule'),
        ),
      ],
    );
  }
}