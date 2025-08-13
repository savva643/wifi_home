import 'package:flutter/material.dart';
import 'developer_settings_screen.dart';
import 'system_settings.dart';
import 'admin_settings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Router Settings'),
      ),
      body: ListView(
        children: [
          _buildSettingsSection(
            context,
            'System',
            [
              _SettingsTile(
                icon: Icons.update,
                title: 'Firmware Update',
                subtitle: 'Current version: v2.1.8',
                page: const SystemSettingsScreen(),
              ),
              _SettingsTile(
                icon: Icons.timer,
                title: 'Time Settings',
                subtitle: 'Automatic time sync',
              ),
              _SettingsTile(
                icon: Icons.language,
                title: 'Language & Region',
              ),
              _SettingsTile(
                icon: Icons.restart_alt,
                title: 'Reboot Router',
                subtitle: 'Last reboot: 2 days ago',
                isAction: true,
                onTap: () => _showRebootDialog(context),
              ),
            ],
          ),
          _buildSettingsSection(
            context,
            'Configuration',
            [
              _SettingsTile(
                icon: Icons.cloud_download,
                title: 'Download Configuration',
              ),
              _SettingsTile(
                icon: Icons.cloud_upload,
                title: 'Upload Configuration',
              ),
              _SettingsTile(
                icon: Icons.backup,
                title: 'Backup & Restore',
              ),
            ],
          ),
          _buildSettingsSection(
            context,
            'Appearance',
            [
              _SettingsTile(
                icon: Icons.palette,
                title: 'Theme Settings',
              ),
              _SettingsTile(
                icon: Icons.contrast,
                title: 'Dark Mode',
                isAction: true,
                onTap: () => _toggleTheme(context),
              ),
            ],
          ),
          _buildSettingsSection(
            context,
            'Administration',
            [
              _SettingsTile(
                icon: Icons.password,
                title: 'Change Admin Password',
                page: const AdminSettingsScreen(),
              ),
              _SettingsTile(
                icon: Icons.developer_mode,
                title: 'Developer Tools',
                onTap: () => _showDeveloperTools(context),
              ),
              _SettingsTile(
                icon: Icons.developer_mode,
                title: 'Developer Settings',
                page: const DeveloperSettingsScreen(), // Обновленная строка
              ),
              _SettingsTile(
                icon: Icons.restore,
                title: 'Factory Reset',
                isAction: true,
                color: Colors.red,
                onTap: () => _showResetDialog(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection(
      BuildContext context, String title, List<_SettingsTile> items) {
    return Card(
      margin: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ...items,
        ],
      ),
    );
  }

  void _showRebootDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reboot Router'),
        content: const Text('Are you sure you want to reboot the router?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Router rebooting...')),
              );
            },
            child: const Text('Reboot'),
          ),
        ],
      ),
    );
  }

  void _showResetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Factory Reset'),
        content: const Text(
            'This will erase all settings and restore factory defaults. Are you sure?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Router resetting...')),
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

  void _toggleTheme(BuildContext context) {
    // Реализация переключения темы
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Theme changed')),
    );
  }

  void _showDeveloperTools(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Developer Tools'),
        content: const SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                decoration: InputDecoration(
                  labelText: 'Router Command Line',
                  border: OutlineInputBorder(),
                ),
                maxLines: 5,
              ),
              SizedBox(height: 20),
              Text('Advanced router configuration'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () {
              // Отправка команд
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Command executed')),
              );
            },
            child: const Text('Execute'),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? page;
  final bool isAction;
  final Color? color;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.page,
    this.isAction = false,
    this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle!) : null,
      trailing: isAction ? null : const Icon(Icons.chevron_right),
      onTap: onTap ??
              () {
            if (page != null) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => page!),
              );
            }
          },
    );
  }
}