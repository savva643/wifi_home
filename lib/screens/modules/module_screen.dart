import 'package:flutter/material.dart';
import 'package:wifi/screens/modules/system_module_screen.dart';
import 'package:wifi/screens/modules/web_module_screen.dart';
import '../../services/api_service.dart';
import '../../widgets/rating_bar.dart';

class ModuleScreen extends StatefulWidget {
  final Module module;
  final VoidCallback onInstall;
  final VoidCallback onUninstall;
  final VoidCallback onUpdate;
  final VoidCallback onBack;

  const ModuleScreen({
    super.key,
    required this.module,
    required this.onInstall,
    required this.onUninstall,
    required this.onUpdate,
    required this.onBack,
  });

  @override
  State<ModuleScreen> createState() => _ModuleScreenState();
}

class _ModuleScreenState extends State<ModuleScreen> {
  late Widget _moduleUi;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadModuleUi();
  }

  void _loadModuleUi() {
    setState(() => _isLoading = true);

    try {
      // Загружаем UI в зависимости от типа, указанного в конфиге модуля
      switch (widget.module.uiType) {
        case 'web':
          _moduleUi = ModuleWebUi(
            modulePath: widget.module.installPath!,
            moduleId: widget.module.id,
          );
          break;
        case 'system':
        default:
          _moduleUi = ModuleSystemUi(
            elements: widget.module.uiConfig ?? [],
            onSave: _saveSystemSettings,
          );
          break;
      }
    } catch (e) {
      _moduleUi = Center(
        child: Text(
          'Failed to load module UI: ${e.toString()}',
          style: const TextStyle(color: Colors.red),
        ),
      );
    }

    setState(() => _isLoading = false);
  }

  Future<void> _saveSystemSettings(Map<String, dynamic> settings) async {
    try {
      // Сохраняем настройки через API
      await ApiService.saveModuleSettings(
        moduleId: widget.module.id,
        settings: settings,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Settings saved successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save settings: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: widget.onBack,
        ),
        title: Text(widget.module.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadModuleUi,
            tooltip: 'Refresh',
          ),
          if (widget.module.installed)
            PopupMenuButton(
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'update',
                  child: Text('Update Module'),
                ),
                const PopupMenuItem(
                  value: 'uninstall',
                  child: Text('Uninstall Module', style: TextStyle(color: Colors.red)),
                ),
              ],
              onSelected: (value) {
                if (value == 'update') widget.onUpdate();
                if (value == 'uninstall') widget.onUninstall();
              },
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          // Информация о модуле
          Expanded(
            child: SingleChildScrollView(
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
                  // Интерфейс модуля
                  Text(
                    'Module Interface',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.5,
                    child: _moduleUi,
                  ),
                ],
              ),
            ),
          ),
          // Кнопка установки (если модуль не установлен)
          if (!widget.module.installed)
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.download),
                  label: const Text('Install Module'),
                  onPressed: widget.onInstall,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeaderSection(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            _getIcon(widget.module.icon),
            size: 40,
            color: Theme.of(context).primaryColor,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.module.name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'by ${widget.module.author}',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 8),
              RatingBar(rating: widget.module.rating),
              const SizedBox(height: 4),
              Text(
                '${widget.module.downloads} downloads • ${widget.module.size}',
                style: TextStyle(
                  fontSize: 12,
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
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.module.description,
          style: const TextStyle(fontSize: 14),
        ),
        const SizedBox(height: 16),
        _buildInfoRow('Version', widget.module.version),
        _buildInfoRow('Category', widget.module.category),
        _buildInfoRow('UI Type', widget.module.uiType),
        _buildInfoRow('Last updated', widget.module.lastUpdated),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 14),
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
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.module.changelog,
          style: const TextStyle(fontSize: 14),
        ),
      ],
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