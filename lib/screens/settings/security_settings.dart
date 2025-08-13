import 'package:flutter/material.dart';

class SecuritySettingsScreen extends StatelessWidget {
  const SecuritySettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Security Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSecurityCard(
            'Admin Password',
            'Change router administration password',
            Icons.password,
                () {},
          ),
          _buildSecurityCard(
            'Firewall',
            'Configure firewall protection level',
            Icons.security,
                () {},
          ),
          _buildSecurityCard(
            'VPN',
            'Set up virtual private network',
            Icons.vpn_lock,
                () {},
          ),
          _buildSecurityCard(
            'MAC Filtering',
            'Allow/block specific devices',
            Icons.devices,
                () {},
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityCard(
      String title, String subtitle, IconData icon, VoidCallback onTap) {
    return Card(
      child: ListTile(
        leading: Icon(icon, size: 32),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}