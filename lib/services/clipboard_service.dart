import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as path;
import 'package:pasteboard/pasteboard.dart';
import '../models/clipboard_item.dart';
import 'settings_service.dart';

/// 存储配置
class StorageConfig {
  static const String _configFolder = 'ClipboardAssistant';
  static const String _historyFile = 'history.json';
  static const String _imageFolder = 'history_images';
  static const int _defaultKeepDays = 7; // 默认保留7天

  static Future<Directory> _getConfigDirectory() async {
    // 获取自定义路径或使用默认路径
    final customPath = SettingsService.customStoragePath;
    final String configPath;
    if (customPath != null && customPath.isNotEmpty) {
      configPath = customPath;
    } else {
      configPath = Platform.environment['APPDATA'] ?? '';
    }

    final configDir = Directory(path.join(configPath, _configFolder));
    if (!await configDir.exists()) {
      await configDir.create(recursive: true);
    }
    return configDir;
  }

  static Future<Directory> getImageDirectory() async {
    final configDir = await _getConfigDirectory();
    final imageDir = Directory(path.join(configDir.path, _imageFolder));
    if (!await imageDir.exists()) {
      await imageDir.create(recursive: true);
    }
    return imageDir;
  }

  static Future<File> getHistoryFile() async {
    final configDir = await _getConfigDirectory();
    return File(path.join(configDir.path, _historyFile));
  }

  static int get defaultKeepDays => _defaultKeepDays;
}

/// 剪切板服务 - 负责剪切板数据的存取和监听
class ClipboardService {
  final List<ClipboardItem> _items = [];
  String _lastClipboardContent = '';
  Timer? _monitorTimer;
  int _currentStorageBytes = 0;
  int _keepDays = StorageConfig.defaultKeepDays;

  // 监听器
  final List<VoidCallback> _listeners = [];

  List<ClipboardItem> get items => List.unmodifiable(_items);
  int get currentStorageBytes => _currentStorageBytes;
  int get keepDays => _keepDays;

  /// 初始化服务
  Future<void> init() async {
    await _loadHistory();
    await _cleanupInvalidImages();
    _startMonitor();
  }

  /// 释放资源
  void dispose() {
    _monitorTimer?.cancel();
    _monitorTimer = null;
  }

  /// 添加监听器
  void addListener(VoidCallback callback) {
    _listeners.add(callback);
  }

  /// 移除监听器
  void removeListener(VoidCallback callback) {
    _listeners.remove(callback);
  }

  void _notifyListeners() {
    for (final callback in _listeners) {
      callback();
    }
  }

  /// 更新存储信息（供外部调用）
  void updateStorageInfo() {
    _updateStorageInfo();
  }

  // ============ 历史记录相关 ============

  Future<void> _loadHistory() async {
    try {
      final historyFile = await StorageConfig.getHistoryFile();
      if (await historyFile.exists()) {
        final content = await historyFile.readAsString();
        final List<dynamic> jsonList = jsonDecode(content);
        _items.clear();
        for (dynamic itemJson in jsonList) {
          try {
            final item = ClipboardItem.fromMap(itemJson as Map<String, dynamic>);
            // 检查图片是否存在
            if (item.isImage) {
              final file = File(item.content);
              if (await file.exists()) {
                _items.add(item);
              }
            } else {
              _items.add(item);
            }
          } catch (e) {
            // 忽略解析错误
          }
        }
        _sortItems();
      }
    } catch (e) {
      // 忽略加载错误
    }
    _updateStorageInfo();
  }

  Future<void> _saveHistory() async {
    try {
      final historyFile = await StorageConfig.getHistoryFile();
      final jsonList = _items.map((item) => item.toMap()).toList();
      await historyFile.writeAsString(jsonEncode(jsonList));
      _updateStorageInfo();
      _notifyListeners();
    } catch (e) {
      // 忽略保存错误
    }
  }

  void _updateStorageInfo() {
    int totalBytes = 0;
    // 计算文本内容大小
    for (final item in _items) {
      totalBytes += item.content.length * 2;
    }
    // 估算图片文件大小
    try {
      StorageConfig.getImageDirectory().then((dir) async {
        if (await dir.exists()) {
          await for (final entity in dir.list()) {
            if (entity is File) {
              totalBytes += await entity.length();
            }
          }
        }
        _currentStorageBytes = totalBytes;
        _notifyListeners();
      });
    } catch (e) {
      _currentStorageBytes = totalBytes;
    }
  }

  /// 清理不存在的图片记录
  Future<void> _cleanupInvalidImages() async {
    _items.removeWhere((item) {
      if (item.isImage) {
        final file = File(item.content);
        return !file.existsSync();
      }
      return false;
    });
    await _saveHistory();
  }

  // ============ 剪切板监听 ============

  void _startMonitor() {
    _monitorTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      _checkClipboard();
    });
  }

  /// 检查剪切板内容并更新
  Future<void> _checkClipboard() async {
    try {
      // 使用 pasteboard 插件检测图片
      final Uint8List? imageBytes = await Pasteboard.image;
      if (imageBytes != null) {
        // 检测到图片
        final String imageHash = _getImageHash(imageBytes);
        if (imageHash != _lastClipboardContent) {
          _lastClipboardContent = imageHash;
          await addImageItem(imageBytes);
        }
        return;
      }

      // 使用 pasteboard 插件检测文本
      final String? text = await Pasteboard.text;
      if (text != null && text.isNotEmpty) {
        if (text != _lastClipboardContent) {
          _lastClipboardContent = text;
          await addTextItem(text);
        }
      }
    } catch (e) {
      // 忽略剪贴板访问错误
    }
  }

  /// 计算图片哈希值用于去重
  String _getImageHash(Uint8List bytes) {
    return 'image:${bytes.length}';
  }

  // ============ 业务操作 ============

  /// 添加文本记录
  Future<void> addTextItem(String content) async {
    // 判空
    if (content.trim().isEmpty) return;
    final existingIndex = _items.indexWhere(
      (item) => !item.isImage && item.content == content,
    );
    if (existingIndex != -1) {
      // 找到已存在的记录，移除后重新插入顶部（更新时间戳）
      final existingItem = _items.removeAt(existingIndex);
      final newItem = existingItem.copyWithTimestamp(DateTime.now());
      _items.insert(0, newItem);
    } else {
      final newItem = ClipboardItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: ClipboardType.text,
        content: content,
        timestamp: DateTime.now(),
      );
      _items.insert(0, newItem);
      if (_items.length > 100) {
        _items.removeLast();
      }
    }
    _sortItems();
    await _saveHistory();
  }

  /// 添加图片记录
  Future<void> addImageItem(Uint8List imageBytes) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final imagePath = await ImageStorage.saveImage(imageBytes, id);

    print('Image saved to $imagePath');
    final newItem = ClipboardItem(
      id: id,
      type: ClipboardType.image,
      content: imagePath,
      timestamp: DateTime.now(),
    );

    // 检查是否已有相同图片
    final existingIndex = _items.indexWhere(
      (item) => item.isImage && item.content == imagePath,
    );
    if (existingIndex != -1) {
      _items.removeAt(existingIndex);
    }

    _items.insert(0, newItem);
    if (_items.length > 50) {
      final removed = _items.removeLast();
      if (removed.isImage) {
        await ImageStorage.deleteImage(removed.content);
      }
    }

    _sortItems();
    await _saveHistory();
  }

  /// 切换置顶状态
  Future<void> togglePin(String id) async {
    final index = _items.indexWhere((item) => item.id == id);
    if (index != -1) {
      _items[index].isPinned = !_items[index].isPinned;
      _sortItems();
      await _saveHistory();
    }
  }

  /// 删除记录
  Future<void> deleteItem(String id) async {
    final index = _items.indexWhere((item) => item.id == id);
    if (index != -1) {
      final item = _items[index];
      if (item.isImage) {
        await ImageStorage.deleteImage(item.content);
      }
      _items.removeAt(index);
      await _saveHistory();
    }
  }

  /// 清空所有历史
  Future<void> clearAll() async {
    await ImageStorage.clearAllImages();
    _items.clear();
    await _saveHistory();
  }

  /// 复制文本到系统剪切板
  Future<void> copyToClipboard(String content) async {
    try {
      Pasteboard.writeText(content);
      _lastClipboardContent = content;
    } catch (e) {
      // 忽略错误
    }
  }

  /// 复制图片到系统剪切板
  Future<void> copyImageToClipboard(Uint8List imageBytes) async {
    try {
      await Pasteboard.writeImage(imageBytes);
      _lastClipboardContent = _getImageHash(imageBytes);
    } catch (e) {
      // 忽略错误
    }
  }

  /// 搜索记录
  List<ClipboardItem> search(String query) {
    if (query.isEmpty) return _items;
    return _items
        .where((item) =>
            !item.isImage &&
            item.content.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  /// 加载图片
  Future<Uint8List?> loadImage(String id) async {
    final item = _items.firstWhere((item) => item.id == id);
    if (item.isImage) {
      return await ImageStorage.loadImage(item.content);
    }
    return null;
  }

  /// 设置保留天数
  Future<void> setKeepDays(int days) async {
    _keepDays = days;
  }

  /// 清理过期图片
  Future<void> cleanupExpiredImages() async {
    await ImageStorage.cleanOldImages(_keepDays);
    await _cleanupInvalidImages();
  }

  /// 排序：置顶优先，然后按时间降序
  void _sortItems() {
    _items.sort((a, b) {
      if (a.isPinned && !b.isPinned) return -1;
      if (!a.isPinned && b.isPinned) return 1;
      return b.timestamp.compareTo(a.timestamp);
    });
  }
}
