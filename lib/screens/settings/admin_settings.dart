import 'package:flutter/material.dart';

class AdminSettingsScreen extends StatelessWidget {
  const AdminSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Administration')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Change Admin Password', style: TextStyle(fontSize: 18)),
          const SizedBox(height: 16),
          TextFormField(
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Current Password'),
          ),
          TextFormField(
            obscureText: true,
            decoration: const InputDecoration(labelText: 'New Password'),
          ),
          TextFormField(
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Confirm New Password'),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {},
            child: const Text('Change Password'),
          ),
          const Divider(height: 40),
          ListTile(
            leading: const Icon(Icons.backup, color: Colors.blue),
            title: const Text('Backup Configuration'),
            subtitle: const Text('Save current settings to file'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.restore, color: Colors.orange),
            title: const Text('Restore Configuration'),
            subtitle: const Text('Load settings from backup file'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.restore_page, color: Colors.red),
            title: const Text('Factory Reset'),
            subtitle: const Text('Erase all settings and restore defaults'),
            onTap: () => _showResetDialog(context),
          ),
        ],
      ),
    );
  }

  void _showResetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Factory Reset'),
        content: const Text('This will erase ALL settings and cannot be undone. Continue?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              // Реализация сброса
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Router reset to factory defaults')),
              );
            },
            child: const Text(
              'Reset',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}