`pasteboard` 是一款用于 Flutter 框架的剪贴板操作插件，支持跨平台读取图片/文件、写入文件到剪贴板。以下是基于官方文档的 **完整使用指南**，包含环境配置、核心功能调用、平台特殊设置及常见问题解决：


### 三、核心功能：API 调用示例
插件提供两类核心能力：**写入文件到剪贴板**、**读取剪贴板中的文件/图片**，所有操作均为异步方法，需使用 `async/await` 处理。

#### 1. 写入文件到剪贴板
通过 `Pasteboard.writeFiles()` 方法，将本地文件路径列表写入剪贴板（支持多文件）：
```dart
import 'package:pasteboard/pasteboard.dart';  // 导入插件

// 异步方法：写入文件到剪贴板
Future<void> writeFilesToClipboard() async {
  // 1. 准备本地文件路径（替换为你的实际文件路径，支持多文件）
  final List<String> filePaths = [
    '/storage/emulated/0/Documents/test.pdf',  // 示例：Android 文件路径
    '/Users/xxx/Documents/image.png'          // 示例：macOS 文件路径
  ];

  // 2. 调用插件方法写入剪贴板（需用 try-catch 捕获可能的异常）
  try {
    await Pasteboard.writeFiles(filePaths);
    print("文件写入剪贴板成功！");
  } catch (e) {
    print("文件写入失败：$e");
  }
}
```


#### 2. 读取剪贴板中的文件
通过 `Pasteboard.files()` 方法，获取剪贴板中所有文件的信息（返回值为文件路径列表）：
```dart
import 'package:pasteboard/pasteboard.dart';

// 异步方法：读取剪贴板中的文件
Future<void> readFilesFromClipboard() async {
  try {
    // 调用插件方法读取文件
    final List<String> clipboardFiles = await Pasteboard.files();
    
    if (clipboardFiles.isNotEmpty) {
      print("剪贴板中有 ${clipboardFiles.length} 个文件：");
      for (final path in clipboardFiles) {
        print("- 文件路径：$path");
      }
    } else {
      print("剪贴板中无文件");
    }
  } catch (e) {
    print("文件读取失败：$e");
  }
}
```


#### 3. 读取剪贴板中的图片
通过 `Pasteboard.image` 属性，直接获取剪贴板中图片的字节数据（`Uint8List?` 类型，null 表示无图片）：
```dart
import 'package:pasteboard/pasteboard.dart';
import 'dart:typed_data';  // 需导入字节数据类型

// 异步方法：读取剪贴板中的图片
Future<void> readImageFromClipboard() async {
  try {
    // 调用插件属性获取图片字节
    final Uint8List? imageBytes = await Pasteboard.image;
    
    if (imageBytes != null) {
      print("剪贴板中图片字节长度：${imageBytes.length} 字节");
      // 可将字节数据转为 Image 组件显示：Image.memory(imageBytes)
    } else {
      print("剪贴板中无图片");
    }
  } catch (e) {
    print("图片读取失败：$e");
  }
}
```