import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:path/path.dart' as path;

/// 剪切板内容类型
enum ClipboardType { text, image }

/// 剪切板记录数据模型
class ClipboardItem {
  final String id;
  final ClipboardType type;
  final String content; // 文本内容 或 图片路径
  final DateTime timestamp;
  bool isPinned; // 是否固定

  ClipboardItem({
    required this.id,
    required this.type,
    required this.content,
    required this.timestamp,
    this.isPinned = false,
  });

  /// 判断是否为图片
  bool get isImage => type == ClipboardType.image;

  /// 获取显示用的内容（文本或图片路径）
  String get displayContent => content;

  /// 转换为 Map 存储格式
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.index,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
      'isPinned': isPinned ? '1' : '0',
    };
  }

  /// 从 Map 解析为对象
  factory ClipboardItem.fromMap(Map<String, dynamic> map) {
    return ClipboardItem(
      id: map['id'],
      type: ClipboardType.values[map['type'] ?? 0],
      content: map['content'] ?? '',
      timestamp: DateTime.parse(map['timestamp'] ?? DateTime.now().toIso8601String()),
      isPinned: map['isPinned'] == '1',
    );
  }

  /// 复制并更新时间戳
  ClipboardItem copyWithTimestamp(DateTime newTimestamp) {
    return ClipboardItem(
      id: id,
      type: type,
      content: content,
      timestamp: newTimestamp,
      isPinned: isPinned,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ClipboardItem && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  /// 获取相对时间格式化字符串（如：刚刚、5分钟前、2小时前、3天前）
  String getRelativeTime() {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inSeconds < 60) {
      return '刚刚';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}分钟前';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}小时前';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}天前';
    } else {
      // 超过7天显示具体日期
      return '${timestamp.month}/${timestamp.day}';
    }
  }
}

/// 图片存储工具类
class ImageStorage {
  static const String _imageFolder = 'history_images';

  /// 获取图片存储目录
  static Future<Directory> getImageDirectory() async {
    final docsDir = await _getBaseDirectory();
    final imageDir = Directory(path.join(docsDir.path, _imageFolder));
    if (!await imageDir.exists()) {
      await imageDir.create(recursive: true);
    }
    return imageDir;
  }

  /// 获取基础目录
  static Future<Directory> _getBaseDirectory() async {
    final appDir = await _getAppSupportDir();
    return appDir;
  }

  /// 获取应用支持目录
  static Future<Directory> _getAppSupportDir() async {
    final Directory appSupportDir;
    if (Platform.isWindows) {
      final appData = Platform.environment['APPDATA'] ?? '';
      appSupportDir = Directory(path.join(appData, 'ClipboardAssistant'));
    } else if (Platform.isMacOS) {
      final home = Platform.environment['HOME'] ?? '';
      appSupportDir = Directory(path.join(home, 'Library', 'Application Support', 'ClipboardAssistant'));
    } else {
      // Linux/Android
      final home = Platform.environment['HOME'] ?? '';
      appSupportDir = Directory(path.join(home, '.config', 'clipboard_assistant'));
    }

    if (!await appSupportDir.exists()) {
      await appSupportDir.create(recursive: true);
    }
    return appSupportDir;
  }

  /// 保存图片
  static Future<String> saveImage(Uint8List imageBytes, String id) async {
    final imageDir = await getImageDirectory();
    final extension = _detectExtension(imageBytes);
    final fileName = '$id$extension';
    final file = File(path.join(imageDir.path, fileName));
    await file.writeAsBytes(imageBytes);
    return file.path;
  }

  /// 检测图片格式
  static String _detectExtension(Uint8List bytes) {
    if (bytes.length >= 4) {
      // PNG: 89 50 4E 47
      if (bytes[0] == 0x89 && bytes[1] == 0x50) return '.png';
      // JPEG: FF D8 FF
      if (bytes[0] == 0xFF && bytes[1] == 0xD8) return '.jpg';
      // GIF: 47 49 46 38
      if (bytes[0] == 0x47 && bytes[1] == 0x49) return '.gif';
      // WebP: 52 49 46 46 (RIFF) + 57 45 42 50 (WEBP)
      if (bytes.length >= 12 &&
          bytes[0] == 0x52 && bytes[1] == 0x49 &&
          bytes[8] == 0x57 && bytes[9] == 0x45) return '.webp';
    }
    return '.png'; // 默认 PNG
  }

  /// 加载图片
  static Future<Uint8List?> loadImage(String filePath) async {
    final file = File(filePath);
    if (await file.exists()) {
      return await file.readAsBytes();
    }
    return null;
  }

  /// 删除图片
  static Future<void> deleteImage(String filePath) async {
    final file = File(filePath);
    if (await file.exists()) {
      await file.delete();
    }
  }

  /// 删除所有图片
  static Future<void> clearAllImages() async {
    try {
      final imageDir = await getImageDirectory();
      if (await imageDir.exists()) {
        await for (final entity in imageDir.list()) {
          await entity.delete();
        }
      }
    } catch (e) {
      // 忽略清理错误
    }
  }

  /// 检查图片文件是否存在
  static Future<bool> imageExists(String filePath) async {
    final file = File(filePath);
    return await file.exists();
  }

  /// 清理过期图片（保留指定天数内的）
  static Future<void> cleanOldImages(int keepDays) async {
    try {
      final imageDir = await getImageDirectory();
      if (!await imageDir.exists()) return;

      final cutoffDate = DateTime.now().subtract(Duration(days: keepDays));

      await for (final entity in imageDir.list()) {
        if (entity is File) {
          final stat = await entity.stat();
          if (stat.modified.isBefore(cutoffDate)) {
            await entity.delete();
          }
        }
      }
    } catch (e) {
      // 忽略清理错误
    }
  }
}
