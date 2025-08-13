import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ModuleCard extends StatelessWidget {
  final IModule module;
  final bool isInstalled;
  final Future<void> Function() onInstall;
  final Future<void> Function() onUninstall;
  final VoidCallback onOpen;
  final Future<void> Function() onUpdate;

  const ModuleCard({
    super.key,
    required this.module,
    required this.isInstalled,
    required this.onInstall,
    required this.onUninstall,
    required this.onOpen,
    required this.onUpdate,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(_getIcon(module.icon), size: 24),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      module.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (isInstalled)
                    const Icon(Icons.check_circle, size: 16, color: Colors.green),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                module.description,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),
              Row(
                children: [
                  Text(
                    'v${module.version}',
                    style: const TextStyle(fontSize: 11),
                  ),
                  const Spacer(),
                  if (module is StoreModule) ...[
                    Icon(Icons.star, size: 14, color: Colors.amber),
                    Text(
                      (module as StoreModule).rating.toStringAsFixed(1),
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              isInstalled
                  ? Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onOpen,
                      child: const Text('Open'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () async {
                      await onUninstall();
                    },
                    color: Colors.red,
                  ),
                ],
              )
                  : ElevatedButton(
                onPressed: onInstall,
                child: const Text('Install'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getIcon(String iconName) {
    switch (iconName) {
      case 'ad_block': return Icons.block;
      case 'vpn': return Icons.vpn_lock;
      case 'parental': return Icons.family_restroom;
      case 'analytics': return Icons.analytics;
      case 'tor': return Icons.security;
      case 'dns': return Icons.dns;
      case 'qos': return Icons.tune;
      case 'storage': return Icons.usb;
      case 'wol': return Icons.power;
      default: return Icons.extension;
    }
  }
}