import 'dart:io';
import 'dart:ui';
import 'package:path/path.dart' as path;

/// 设置服务 - 管理应用设置
class SettingsService {
  static const String _configFileName = 'settings.json';
  static const String _defaultFolder = 'ClipboardAssistant';
  static String? _customStoragePath;
  static VoidCallback? _onStoragePathChanged;

  /// 获取自定义存储路径
  static String? get customStoragePath => _customStoragePath;

  /// 初始化设置
  static Future<void> init() async {
    await _loadSettings();
  }

  /// 注册存储路径变化监听
  static void setOnStoragePathChanged(VoidCallback? callback) {
    _onStoragePathChanged = callback;
  }

  /// 加载设置
  static Future<void> _loadSettings() async {
    try {
      final configDir = await _getConfigDir();
      final configFile = File(path.join(configDir.path, _configFileName));
      if (await configFile.exists()) {
        final content = await configFile.readAsString();
        final Map<String, dynamic> json = {
          ...{'customStoragePath': ''},
          ...Map<String, dynamic>.from(_parseJson(content))
        };
        _customStoragePath = json['customStoragePath'] as String?;
      }
    } catch (e) {
      _customStoragePath = null;
    }
  }

  static Map<String, dynamic> _parseJson(String content) {
    try {
      final RegExp regex = RegExp(r'\{([^{}]*)\}');
      final match = regex.firstMatch(content);
      if (match == null) return {};
      final jsonStr = '{${match.group(1)}}';
      final result = <String, dynamic>{};
      final pairs = jsonStr.split(',');
      for (final pair in pairs) {
        final parts = pair.split(':');
        if (parts.length == 2) {
          final key = parts[0].trim().replaceAll('"', '');
          final value = parts[1].trim().replaceAll('"', '');
          result[key] = value;
        }
      }
      return result;
    } catch (e) {
      return {};
    }
  }

  /// 获取配置目录
  static Future<Directory> _getConfigDir() async {
    final String configPath = Platform.environment['APPDATA'] ?? '';
    final configDir = Directory(path.join(configPath, _defaultFolder));
    if (!await configDir.exists()) {
      await configDir.create(recursive: true);
    }
    return configDir;
  }

  /// 保存设置
  static Future<void> _saveSettings() async {
    try {
      final configDir = await _getConfigDir();
      final configFile = File(path.join(configDir.path, _configFileName));
      final content = '{"customStoragePath":"${_customStoragePath ?? ''}"}';
      await configFile.writeAsString(content);
    } catch (e) {
      // 忽略保存错误
    }
  }

  /// 获取默认配置目录路径
  static Future<String> getDefaultConfigPath() async {
    final configDir = await _getConfigDir();
    return configDir.path;
  }

  /// 获取实际使用的配置目录路径
  static Future<String> getActualConfigPath() async {
    if (_customStoragePath != null && _customStoragePath!.isNotEmpty) {
      return _customStoragePath!;
    }
    return getDefaultConfigPath();
  }

  /// 设置自定义存储路径
  static Future<void> setCustomStoragePath(String? path) async {
    _customStoragePath = path;
    await _saveSettings();
    // 通知监听器
    _onStoragePathChanged?.call();
  }

  /// 打开文件夹
  static Future<void> openStorageFolder() async {
    final configPath = await getActualConfigPath();
    final directory = Directory(configPath);
    if (await directory.exists()) {
      if (Platform.isWindows) {
        await Process.run('explorer.exe', [configPath]);
      }
    }
  }
}
