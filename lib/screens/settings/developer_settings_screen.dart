import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DeveloperSettingsScreen extends StatefulWidget {
  const DeveloperSettingsScreen({super.key});

  @override
  State<DeveloperSettingsScreen> createState() => _DeveloperSettingsScreenState();
}

class _DeveloperSettingsScreenState extends State<DeveloperSettingsScreen> {
  bool _developerMode = false;
  bool _allowExternalModules = false;
  late SharedPreferences _prefs;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      _developerMode = _prefs.getBool('developer_mode') ?? false;
      _allowExternalModules = _prefs.getBool('allow_external_modules') ?? false;
    });
  }

  Future<void> _saveDeveloperMode(bool value) async {
    await _prefs.setBool('developer_mode', value);
    if (!value) {
      await _saveAllowExternalModules(false);
    }
    setState(() => _developerMode = value);
  }

  Future<void> _saveAllowExternalModules(bool value) async {
    await _prefs.setBool('allow_external_modules', value);
    setState(() => _allowExternalModules = value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Developer Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Developer Mode'),
            value: _developerMode,
            onChanged: _saveDeveloperMode,
          ),
          const SizedBox(height: 8),
          AnimatedOpacity(
            opacity: _developerMode ? 1.0 : 0.5,
            duration: const Duration(milliseconds: 300),
            child: IgnorePointer(
              ignoring: !_developerMode,
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Allow External Modules'),
                    subtitle: const Text('Enable installation of modules from unofficial sources'),
                    value: _allowExternalModules,
                    onChanged: _developerMode ? _saveAllowExternalModules : null,
                  ),
                  const SizedBox(height: 16),
                  if (_allowExternalModules)
                    const Text(
                      'Warning: Installing modules from untrusted sources may compromise your system security',
                      style: TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}