// lib/screens/modules_market_screen.dart
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/module_card.dart';
import 'module_detail_screen.dart';

class ModulesMarketScreen extends StatefulWidget {
  const ModulesMarketScreen({super.key});

  @override
  State<ModulesMarketScreen> createState() => _ModulesMarketScreenState();
}

class _ModulesMarketScreenState extends State<ModulesMarketScreen> {
  late Future<List<Module>> _modulesFuture;
  final List<Module> _installedModules = [];

  @override
  void initState() {
    super.initState();
    _loadModules();
  }

  void _loadModules() {
    setState(() {
      _modulesFuture = ApiService.fetchModules().then((modules) {
        _installedModules.clear();
        _installedModules.addAll(modules.where((m) => m.installed));
        return modules;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            title: const Text('Modules Market'),
            floating: true,
            pinned: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _loadModules,
              ),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: FutureBuilder<List<Module>>(
              future: _modulesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snapshot.hasError) {
                  return SliverFillRemaining(
                    child: Center(child: Text('Error: ${snapshot.error}')),
                  );
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const SliverFillRemaining(
                    child: Center(child: Text('No modules available')),
                  );
                }

                return SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 3.3, // Увеличили соотношение сторон
                  ),
                  delegate: SliverChildBuilderDelegate(
                        (context, index) {
                      final module = snapshot.data![index];
                      return ModuleCard(
                        module: module,
                        onInstall: () => _installModule(module),
                        onUninstall: () => _uninstallModule(module),
                        onOpen: () => _openModuleDetail(module, context),
                        onUpdate: () => _updateModule(module), isInstalled: false,
                      );
                    },
                    childCount: snapshot.data!.length,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _installModule(Module module) async {
    try {
      final success = await ApiService.installModule(module.id);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${module.name} installed')),
        );
        _loadModules();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Install failed: $e')),
      );
    }
  }

  Future<void> _uninstallModule(Module module) async {
    try {
      final success = await ApiService.uninstallModule(module.id);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${module.name} uninstalled')),
        );
        _loadModules();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Uninstall failed: $e')),
      );
    }
  }

  Future<void> _updateModule(Module module) async {
    try {
      final success = await ApiService.updateModule(module.id);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${module.name} updated')),
        );
        _loadModules();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Update failed: $e')),
      );
    }
  }

  void _openModuleDetail(Module module, BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ModuleDetailScreen(
          module: module,
          onInstall: () => _installModule(module),
          onUninstall: () => _uninstallModule(module),
          onUpdate: () => _updateModule(module),
        ),
      ),
    );
  }
}