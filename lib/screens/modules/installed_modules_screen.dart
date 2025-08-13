import 'dart:convert';
import 'dart:io';
import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:file_picker/file_picker.dart';
import '../../services/api_service.dart';
import '../../widgets/module_card.dart';
import 'module_screen.dart';

class InstalledModulesScreen extends StatefulWidget {
  const InstalledModulesScreen({super.key});

  @override
  State<InstalledModulesScreen> createState() => _InstalledModulesScreenState();
}

class _InstalledModulesScreenState extends State<InstalledModulesScreen> {
  final List<InstalledModule> _modules = [];
  bool _isLoading = true;
  bool _allowExternalModules = false;
  late SharedPreferences _prefs;

  late Directory _modulesDir;

  @override
  void initState() {
    super.initState();
    _initModulesDirectory();
    _initData();
  }

  Future<void> _initModulesDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    _modulesDir = Directory('${appDir.path}/modules');
    if (!await _modulesDir.exists()) {
      await _modulesDir.create(recursive: true);
    }
  }

  Future<void> _prepareModuleDirectory(Directory moduleDir) async {
    if (await moduleDir.exists()) {
      await moduleDir.delete(recursive: true);
    }
    await moduleDir.create(recursive: true);
  }

  Future<void> _processModuleArchive(PlatformFile platformFile, Directory targetDir) async {
    try {
      // Копируем архив во временный файл
      final tempArchive = File('${targetDir.path}/temp_module.rtmod');
      await tempArchive.writeAsBytes(await File(platformFile.path!).readAsBytes());

      // Распаковываем
      final bytes = await tempArchive.readAsBytes();
      final archive = ZipDecoder().decodeBytes(bytes);

      // Проверяем структуру архива
      bool hasConfig = archive.files.any((f) => f.name.contains('config.json'));
      if (!hasConfig) throw Exception('Archive does not contain config.json');

      // Извлекаем файлы
      for (final file in archive.files) {
        final outputPath = '${targetDir.path}/${file.name}';
        if (file.isFile) {
          final outputFile = File(outputPath);
          await outputFile.parent.create(recursive: true);
          await outputFile.writeAsBytes(file.content as List<int>);
        }
      }

      // Удаляем временный архив
      await tempArchive.delete();
    } catch (e) {
      await targetDir.delete(recursive: true);
      throw Exception('Failed to process module archive: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> _validateModuleContents(Directory moduleDir) async {
    final configFile = File('${moduleDir.path}/config.json');

    if (!await configFile.exists()) {
      // Дополнительная проверка (может быть в поддиректории)
      final possiblePaths = [
        'config.json',
        '${moduleDir.name}/config.json',
        'module/config.json'
      ];

      for (final path in possiblePaths) {
        final possibleFile = File('${moduleDir.path}/$path');
        if (await possibleFile.exists()) {
          return json.decode(await possibleFile.readAsString());
        }
      }

      throw Exception('config.json not found in any standard location');
    }

    try {
      return json.decode(await configFile.readAsString());
    } catch (e) {
      throw Exception('Failed to parse config.json: ${e.toString()}');
    }
  }




  Future<void> _installFromFile() async {
    if (!_allowExternalModules) {
      _showPermissionDialog();
      return;
    }

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['rtmod'],
      );

      if (result == null || result.files.isEmpty) return;

      final platformFile = result.files.first;
      final moduleName = platformFile.name.replaceAll('.rtmod', '');
      final moduleDir = Directory('${_modulesDir.path}/$moduleName');

      // 1. Подготовка директории
      await _prepareModuleDirectory(moduleDir);

      // 2. Сохранение и распаковка архива
      await _processModuleArchive(platformFile, moduleDir);

      // 3. Валидация модуля
      final config = await _validateModuleContents(moduleDir);

      // 4. Создание объекта модуля
      final newModule = InstalledModule(
        id: config['id'] ?? 'custom_${DateTime.now().millisecondsSinceEpoch}',
        name: config['name'] ?? moduleName,
        icon: config['icon'] ?? 'extension',
        description: config['description'] ?? 'No description provided',
        version: config['version'] ?? '1.0.0',
        installed: true,
        author: config['author'] ?? 'Unknown',
        rating: config['rating']?.toDouble() ?? 0.0,
        downloads: config['downloads'] ?? 0,
        size: '${platformFile.size} bytes',
        category: config['category'] ?? 'general',
        changelog: config['changelog'] ?? 'No changelog available',
        lastUpdated: DateTime.now().toIso8601String(),
        uiType: config['ui_type'] ?? 'system',
        installedAt: DateTime.now(),
        installPath: moduleDir.path,
      );

      setState(() => _modules.add(newModule));
      await _saveModules();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Module "${newModule.name}" installed successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Installation failed: ${e.toString()}')),
      );
      debugPrint('Installation error details: $e');
    }
  }

  Future<void> _extractModule(File archiveFile, Directory targetDir) async {
    try {
      debugPrint('Extracting module to: ${targetDir.path}');

      final bytes = await archiveFile.readAsBytes();
      if (bytes.isEmpty) throw Exception('Archive is empty');

      final archive = ZipDecoder().decodeBytes(bytes);
      debugPrint('Archive contains ${archive.files.length} files');

      bool configFound = false;

      for (final file in archive.files) {
        if (file.name.contains('config.json')) configFound = true;

        final outputPath = '${targetDir.path}/${file.name}';
        debugPrint('Extracting: ${file.name} to $outputPath');

        if (file.isFile) {
          final outFile = File(outputPath);
          await outFile.parent.create(recursive: true);
          await outFile.writeAsBytes(file.content as List<int>);
        }
      }

      if (!configFound) {
        throw Exception('config.json not found in archive');
      }
    } catch (e) {
      debugPrint('Extraction failed: $e');
      await targetDir.delete(recursive: true);
      rethrow;
    }
  }

  Future<void> _uninstallModule(String moduleId) async {
    try {
      final module = _modules.firstWhere((m) => m.id == moduleId);
      final moduleDir = Directory(module.installPath!);

      if (await moduleDir.exists()) {
        await moduleDir.delete(recursive: true);
      }

      final success = await ApiService.uninstallModule(moduleId);
      if (success) {
        setState(() => _modules.removeWhere((m) => m.id == moduleId));
        await _saveModules();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Module uninstalled successfully')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Uninstallation failed: ${e.toString()}')),
      );
    }
  }

  Future<void> _initData() async {
    _prefs = await SharedPreferences.getInstance();
    _allowExternalModules = _prefs.getBool('allow_external_modules') ?? false;
    await _loadModules();
    setState(() => _isLoading = false);
  }

  Future<void> _loadModules() async {
    final modulesJson = _prefs.getString('installed_modules');

    if (modulesJson != null) {
      final List<dynamic> modulesList = json.decode(modulesJson);
      setState(() {
        _modules.clear();
        _modules.addAll(
          modulesList.map((m) => InstalledModule.fromMap(m)),
        );
      });
    }
  }

  Future<void> _saveModules() async {
    await _prefs.setString(
      'installed_modules',
      json.encode(_modules.map((m) => m.toMap()).toList()),
    );
  }



  Future<void> _installModule(String moduleId) async {
    try {
      final success = await ApiService.installModule(moduleId);
      if (success) {
        await _loadModules();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Module installed successfully')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Installation failed: ${e.toString()}')),
      );
    }
  }

  

  Future<void> _updateModule(String moduleId) async {
    try {
      final success = await ApiService.updateModule(moduleId);
      if (success) {
        await _loadModules();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Module updated successfully')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Update failed: ${e.toString()}')),
      );
    }
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permission Required'),
        content: const Text('External module installation is disabled. Enable developer mode in settings?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _prefs.setBool('allow_external_modules', true);
              setState(() => _allowExternalModules = true);
              _installFromFile();
            },
            child: const Text('Enable'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Installed Modules'),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_upload),
            onPressed: _installFromFile,
            tooltip: 'Install from file',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _modules.isEmpty
          ? const Center(child: Text('No modules installed'))
          : GridView.builder(
        padding: const EdgeInsets.all(8),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.9,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemCount: _modules.length,
        itemBuilder: (context, index) {
          final module = _modules[index];
          return ModuleCard(
            module: module,
            isInstalled: true,
            onInstall: () => _installModule(module.id),
            onUninstall: () => _uninstallModule(module.id),
            onOpen: () => _openModule(context, module),
            onUpdate: () => _updateModule(module.id),
          );
        },
      ),
    );
  }


  void _openModule(BuildContext context, Module module) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ModuleScreen(
          module: module,
          onInstall: () => _installModule(module.id),
          onUninstall: () => _uninstallModule(module.id),
          onUpdate: () => _updateModule(module.id),
          onBack: () => Navigator.pop(context),
        ),
      ),
    );
  }

  void _showModuleDetails(InstalledModule module) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(module.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              leading: Icon(_getIcon(module.icon)),
              title: Text('Version ${module.version}'),
            ),
            const Divider(),
            Text(module.description),
            const SizedBox(height: 16),
            Text('Installed: ${module.installedAt}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  IconData _getIcon(String iconName) {
    switch (iconName) {
      case 'network': return Icons.wifi;
      case 'security': return Icons.security;
      case 'storage': return Icons.storage;
      default: return Icons.extension;
    }
  }
}