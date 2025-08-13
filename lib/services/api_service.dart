import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String _baseUrl = 'https://keep-pixel.ru/router/api.php';
  static const Map<String, String> _headers = {
    'Content-Type': 'application/x-www-form-urlencoded',
    'Accept': 'application/json',
  };

  static Future<List<Module>> fetchModules() async {
    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: _headers,
        body: {'action': 'get_modules'},
      );

      if (response.statusCode == 200) {
        // Проверяем, что ответ действительно JSON
        if (response.body.startsWith('{') || response.body.startsWith('[')) {
          final decoded = json.decode(response.body);
          if (decoded is Map && decoded.containsKey('modules')) {
            final modules = decoded['modules'] as List;
            return modules.map((m) => Module.fromJson(m)).toList();
          }
          throw Exception('Invalid response format');
        }
        throw Exception('Server returned HTML instead of JSON');
      } else {
        throw Exception('HTTP error ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load modules: $e');
    }
  }

  // Остальные методы остаются без изменений
  static Future<bool> installModule(String moduleId) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/modules/install'),
        headers: _headers,
        body: json.encode({'module_id': moduleId}),
      );
      return _handleResponse(response);
    } catch (e) {
      return false;
    }
  }

  static Future<bool> uninstallModule(String moduleId) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/modules/uninstall'),
        headers: _headers,
        body: json.encode({'module_id': moduleId}),
      );
      return _handleResponse(response);
    } catch (e) {
      return false;
    }
  }

  static Future<bool> updateModule(String moduleId) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/modules/update'),
        headers: _headers,
        body: json.encode({'module_id': moduleId}),
      );
      return _handleResponse(response);
    } catch (e) {
      return false;
    }
  }

  static Future<bool> saveModuleSettings({
    required String moduleId,
    required Map<String, dynamic> settings,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/modules/settings'),
        headers: _headers,
        body: json.encode({
          'module_id': moduleId,
          'settings': settings,
        }),
      );
      return _handleResponse(response);
    } catch (e) {
      return false;
    }
  }

  static bool _handleResponse(http.Response response) {
    if (response.statusCode == 200) {
      try {
        final decoded = json.decode(response.body);
        return decoded['success'] == true;
      } catch (_) {
        return false;
      }
    }
    return false;
  }
}

abstract class IModule {
  String get id;
  String get name;
  String get version;
  String get description;
  String get icon;
  bool get installed;
}

class Module implements IModule {
  @override
  final String id;
  @override
  final String name;
  @override
  final String icon;
  @override
  final String description;
  @override
  final String version;
  @override
  final bool installed;
  final String author;
  final double rating;
  final int downloads;
  final String size;
  final String category;
  final String changelog;
  final String lastUpdated;
  final String? installPath;
  final String uiType;
  final String? uiContent;
  final List<Map<String, dynamic>>? uiConfig;

  Module({
    required this.id,
    required this.name,
    required this.icon,
    required this.description,
    required this.version,
    required this.installed,
    required this.author,
    required this.rating,
    required this.downloads,
    required this.size,
    required this.category,
    required this.changelog,
    required this.lastUpdated,
    required this.uiType,
    this.uiContent,
    this.uiConfig,
    this.installPath,
  });

  factory Module.fromJson(Map<String, dynamic> json) {
    return Module(
      id: json['id'].toString(),
      name: json['name'].toString(),
      icon: json['icon'].toString(),
      description: json['description'].toString(),
      version: json['version'].toString(),
      installed: json['installed'] == true || json['installed'] == 'true',
      author: json['author'].toString(),
      rating: json['rating'] is double ? json['rating'] : double.tryParse(json['rating'].toString()) ?? 0.0,
      downloads: json['downloads'] is int ? json['downloads'] : int.tryParse(json['downloads'].toString()) ?? 0,
      size: json['size'].toString(),
      category: json['category'].toString(),
      changelog: json['changelog']?.toString() ?? 'No changelog available',
      lastUpdated: json['last_updated']?.toString() ?? 'Unknown',
      uiType: json['ui_type']?.toString() ?? 'dart',
      uiContent: json['ui_content']?.toString(),
      uiConfig: json['ui_config'] is List ? List<Map<String, dynamic>>.from(json['ui_config']) : null,
      installPath: json['install_path']?.toString(),
    );
  }
}

class InstalledModule extends Module {
  final DateTime installedAt;

  InstalledModule({
    required super.id,
    required super.name,
    required super.icon,
    required super.description,
    required super.version,
    required super.installed,
    required super.author,
    required super.rating,
    required super.downloads,
    required super.size,
    required super.category,
    required super.changelog,
    required super.lastUpdated,
    required super.uiType,
    required this.installedAt,
    super.uiContent,
    super.uiConfig,
    super.installPath,
  });

  factory InstalledModule.fromModule(Module module, DateTime installedAt) {
    return InstalledModule(
      id: module.id,
      name: module.name,
      icon: module.icon,
      description: module.description,
      version: module.version,
      installed: true,
      author: module.author,
      rating: module.rating,
      downloads: module.downloads,
      size: module.size,
      category: module.category,
      changelog: module.changelog,
      lastUpdated: module.lastUpdated,
      uiType: module.uiType,
      uiContent: module.uiContent,
      uiConfig: module.uiConfig,
      installPath: module.installPath,
      installedAt: installedAt,
    );
  }

  factory InstalledModule.fromMap(Map<String, dynamic> map) {
    return InstalledModule(
      id: map['id'],
      name: map['name'],
      icon: map['icon'],
      description: map['description'],
      version: map['version'],
      installed: true,
      author: map['author'],
      rating: map['rating']?.toDouble() ?? 0.0,
      downloads: map['downloads'] ?? 0,
      size: map['size'] ?? '0',
      category: map['category'] ?? '',
      changelog: map['changelog'] ?? '',
      lastUpdated: map['lastUpdated'] ?? '',
      uiType: map['uiType'] ?? 'dart',
      installedAt: DateTime.parse(map['installedAt']),
      installPath: map['installPath'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'description': description,
      'version': version,
      'author': author,
      'rating': rating,
      'downloads': downloads,
      'size': size,
      'category': category,
      'changelog': changelog,
      'lastUpdated': lastUpdated,
      'uiType': uiType,
      'installedAt': installedAt.toIso8601String(),
      'installPath': installPath,
    };
  }
}

class StoreModule extends Module {
  StoreModule({
    required super.id,
    required super.name,
    required super.icon,
    required super.description,
    required super.version,
    required super.author,
    required super.rating,
    required super.downloads,
    required super.size,
    required super.category,
    super.changelog = 'No changelog available',
    super.lastUpdated = 'Unknown',
    super.uiType = 'dart',
    super.installed = false,
  });

  factory StoreModule.fromJson(Map<String, dynamic> json) {
    return StoreModule(
      id: json['id'].toString(),
      name: json['name'].toString(),
      icon: json['icon'].toString(),
      description: json['description'].toString(),
      version: json['version'].toString(),
      author: json['author'].toString(),
      rating: json['rating'] is double ? json['rating'] : double.tryParse(json['rating'].toString()) ?? 0.0,
      downloads: json['downloads'] is int ? json['downloads'] : int.tryParse(json['downloads'].toString()) ?? 0,
      size: json['size'].toString(),
      category: json['category'].toString(),
    );
  }
}