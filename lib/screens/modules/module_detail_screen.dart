import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/rating_bar.dart';

class ModuleDetailScreen extends StatelessWidget {
  final Module module;
  final VoidCallback onInstall;
  final VoidCallback onUninstall;
  final VoidCallback onUpdate;

  const ModuleDetailScreen({
    super.key,
    required this.module,
    required this.onInstall,
    required this.onUninstall,
    required this.onUpdate,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(module.name),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderSection(context),
            const SizedBox(height: 24),
            _buildInfoSection(),
            const SizedBox(height: 24),
            _buildChangelogSection(),
            const SizedBox(height: 24),
            _buildActionButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderSection(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(
            _getIcon(module.icon),
            size: 48,
            color: Theme.of(context).primaryColor,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                module.name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'by ${module.author}',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 8),
              RatingBar(rating: module.rating),
              const SizedBox(height: 8),
              Text(
                '${module.downloads} downloads • ${module.size}',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'About this module',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          module.description,
          style: const TextStyle(fontSize: 16),
        ),
        const SizedBox(height: 16),
        _buildInfoRow('Version', module.version),
        _buildInfoRow('Category', module.category),
        _buildInfoRow('Last updated', module.lastUpdated),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildChangelogSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Changelog',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          module.changelog,
          style: const TextStyle(fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    if (module.installed) {
      return Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.open_in_new),
              label: const Text(
                'Open Module',
                style: TextStyle(fontSize: 16),
              ),
              onPressed: () {
                // TODO: Добавьте логику открытия модуля
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Opening ${module.name}'),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.update),
                    label: const Text(
                      'Update',
                      style: TextStyle(fontSize: 16),
                    ),
                    onPressed: onUpdate,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    label: const Text(
                      'Remove',
                      style: TextStyle(color: Colors.red, fontSize: 16),
                    ),
                    onPressed: () {
                      _showUninstallDialog(context);
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    } else {
      return SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton.icon(
          icon: const Icon(Icons.download),
          label: const Text(
            'Install Module',
            style: TextStyle(fontSize: 16),
          ),
          onPressed: onInstall,
        ),
      );
    }
  }

  void _showUninstallDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Uninstall Module'),
          content: Text('Are you sure you want to uninstall ${module.name}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                onUninstall();
              },
              child: const Text(
                'Uninstall',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  IconData _getIcon(String iconName) {
    switch (iconName) {
      case 'ad_block':
        return Icons.block;
      case 'vpn':
        return Icons.vpn_lock;
      case 'parental':
        return Icons.family_restroom;
      case 'analytics':
        return Icons.analytics;
      case 'tor':
        return Icons.security;
      case 'dns':
        return Icons.dns;
      case 'qos':
        return Icons.tune;
      case 'storage':
        return Icons.usb;
      case 'wol':
        return Icons.power;
      default:
        return Icons.extension;
    }
  }
}