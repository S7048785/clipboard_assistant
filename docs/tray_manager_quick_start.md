# Flutter 系统托盘快速上手指南

本指南介绍如何使用 `tray_manager` 和 `window_manager` 插件实现 Flutter 桌面应用最小化到系统托盘功能。

## 1. 添加依赖

```yaml
# pubspec.yaml
dependencies:
  tray_manager: ^0.2.3
  window_manager: ^0.5.1
```

执行：
```bash
flutter pub get
```

## 2. 平台配置

### Windows

无需额外配置，但建议安装 [VC++ 运行时](https://aka.ms/vs/17/release/vc_redist.x64.exe)。

### macOS

修改 `macos/Runner/Info.plist`：

```xml
<key>LSMinimumSystemVersion</key>
<string>10.13.0</string>
<key>NSPrincipalClass</key>
<string>NSApplication</string>
<key>LSApplicationRegistersForRemoteNotifications</key>
<true/>
```

## 3. 准备图标资源

在项目根目录创建 `images/` 文件夹，放入托盘图标：

```
project/
├── images/
│   ├── tray_icon.ico      # Windows 使用
│   └── tray_icon.png      # macOS/Linux 使用
└── ...
```

在 `pubspec.yaml` 中声明资源：

```yaml
flutter:
  assets:
    - images/tray_icon.ico
```

## 4. 完整代码示例

### tray_service.dart（托盘服务类）

```dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

/// 系统托盘服务
class TrayService with TrayListener {
  static const String _kShowWindow = 'show_window';
  static const String _kExitApp = 'exit_app';

  bool _isInitialized = false;

  /// 初始化系统托盘
  Future<void> init() async {
    if (_isInitialized) return;

    await trayManager.setIcon(
      Platform.isWindows
          ? 'images/tray_icon.ico'
          : 'images/tray_icon.png',
    );
    await trayManager.setToolTip('应用名称');

    final menu = Menu(
      items: [
        MenuItem(
          key: _kShowWindow,
          label: '显示窗口',
        ),
        MenuItem.separator(),
        MenuItem(
          key: _kExitApp,
          label: '退出应用',
        ),
      ],
    );
    await trayManager.setContextMenu(menu);

    trayManager.addListener(this);
    _isInitialized = true;
  }

  /// 销毁托盘
  Future<void> dispose() async {
    if (_isInitialized) {
      trayManager.removeListener(this);
      await trayManager.destroy();
      _isInitialized = false;
    }
  }

  /// 显示窗口
  Future<void> showWindow() async {
    await windowManager.show();
    await windowManager.focus();
  }

  /// 隐藏窗口（最小化到托盘）
  Future<void> hideWindow() async {
    await windowManager.hide();
  }

  /// 退出应用
  Future<void> exitApp() async {
    await windowManager.close();
  }

  // ========== TrayListener 事件回调 ==========

  @override
  void onTrayIconMouseDown() {
    showWindow();
  }

  @override
  void onTrayIconRightMouseDown() async {
    await trayManager.popUpContextMenu();
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    switch (menuItem.key) {
      case _kShowWindow:
        showWindow();
        break;
      case _kExitApp:
        exitApp();
        break;
    }
  }
}
```

### main.dart（入口文件）

```dart
import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';
import 'services/tray_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();

  // 初始化系统托盘
  final trayService = TrayService();
  await trayService.init();

  // 配置窗口
  const windowOptions = WindowOptions(
    size: Size(800, 600),
    center: true,
    titleBarStyle: TitleBarStyle.hidden,
  );

  windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
  });

  runApp(MyApp(trayService: trayService));
}

class MyApp extends StatelessWidget {
  final TrayService trayService;

  const MyApp({super.key, required this.trayService});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: HomePage(trayService: trayService),
    );
  }
}
```

### 最小化到托盘示例

```dart
class HomePage extends StatelessWidget {
  final TrayService trayService;

  const HomePage({super.key, required this.trayService});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: () => trayService.hideWindow(),
          child: const Text('最小化到托盘'),
        ),
      ),
    );
  }
}
```

## 5. API 参考

### TrayService 方法

| 方法 | 说明 |
|------|------|
| `init()` | 初始化系统托盘 |
| `dispose()` | 销毁托盘资源 |
| `showWindow()` | 显示并聚焦窗口 |
| `hideWindow()` | 隐藏窗口（最小化到托盘） |
| `exitApp()` | 关闭应用 |

### TrayListener 回调

| 回调 | 说明 |
|------|------|
| `onTrayIconMouseDown()` | 单击托盘图标 |
| `onTrayIconRightMouseDown()` | 右键单击托盘图标 |
| `onTrayMenuItemClick(MenuItem)` | 点击菜单项 |

### trayManager 常用方法

```dart
// 设置托盘图标
await trayManager.setIcon('path/to/icon.ico');

// 设置悬浮提示
await trayManager.setToolTip('应用名称');

// 设置右键菜单
await trayManager.setContextMenu(menu);

// 弹出右键菜单
await trayManager.popUpContextMenu();

// 销毁托盘
await trayManager.destroy();
```

### MenuItem 菜单项

```dart
// 普通菜单项
MenuItem(key: 'key', label: '显示文字')

// 分隔线
MenuItem.separator()

// 子菜单
MenuItem(
  key: 'submenu',
  label: '子菜单',
  submenu: Menu(items: [...]),
)
```

## 6. 常见问题

### Q: 图标不显示？
确保 `pubspec.yaml` 中正确声明了资源文件路径。

### Q: 托盘菜单点击无反应？
确保 `trayManager.addListener(this)` 在 `init()` 中调用。

### Q: 如何拦截窗口关闭事件最小化到托盘？
使用 `WindowListener`：

```dart
class _MyPageState extends State<MyPage> with WindowListener {
  @override
  void initState() {
    windowManager.addListener(this);
    super.initState();
  }

  @override
  void onWindowClose() {
    // 拦截关闭，改为隐藏到托盘
    trayService.hideWindow();
  }
}
```

### Q: macOS 点击 Dock 图标没反应？
macOS 需要额外配置 `Info.plist`，见上文平台配置部分。

## 7. 相关资源

- [tray_manager Pub](https://pub.dev/packages/tray_manager)
- [window_manager Pub](https://pub.dev/packages/window_manager)
- [tray_manager GitHub](https://github.com/leanflutter/tray_manager)
