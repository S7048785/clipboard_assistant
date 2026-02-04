import 'dart:io';

import 'package:clipboard_assistant/widgets/main_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:launch_at_startup/launch_at_startup.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:window_manager/window_manager.dart';

import 'theme/app_theme.dart';
import 'services/clipboard_service.dart';
import 'services/tray_service.dart';
import 'services/settings_service.dart';

void main() async {
  // 确保初始化
  WidgetsFlutterBinding.ensureInitialized();

  // 必须先确保 window_manager 初始化
  await windowManager.ensureInitialized();

  // 初始化系统托盘
  final trayService = TrayService();
  await trayService.init();

  // 初始化设置服务
  await SettingsService.init();

  // 配置窗口选项（关键！）
  const windowOptions = WindowOptions(
    size: Size(350, 410),
    minimumSize: Size(350, 410),
    maximumSize: Size(350, 800),
    // 窗口是否始终在最前面
    center: true,
    // 从任务栏中隐藏窗口
    skipTaskbar: true,
    titleBarStyle: TitleBarStyle.hidden,
    backgroundColor: Colors.transparent,
    // 下面这行让窗口变成无边框
    windowButtonVisibility: false,
  );

  // 等待窗口准备好再显示（防止空句柄崩溃）
  windowManager.waitUntilReadyToShow(windowOptions, () async {
    // 设置圆角（Windows 11 有效，Win10 也能生效但视觉稍弱）
    await windowManager.setAsFrameless(); // 无边框
    await windowManager.setBackgroundColor(Colors.transparent);
    await windowManager.setResizable(true);

    // 启用失去焦点最小化功能
    await _setupBlurOnFocusLost();
    await windowManager.show();
  });

  // 初始化服务
  final clipboardService = ClipboardService();
  await clipboardService.init();

  // 获取应用信息
  PackageInfo packageInfo = await PackageInfo.fromPlatform();

  // 设置开机自启
  launchAtStartup.setup(
    appName: packageInfo.appName,
    appPath: Platform.resolvedExecutable,
    packageName: 'dev.leanflutter.examples.launchatstartupexample', // 仅用于MSIX支持
  );

  runApp(ClipboardAssistantApp(
    clipboardService: clipboardService,
    trayService: trayService,
  ));
}

/// 设置失去焦点时自动最小化
Future<void> _setupBlurOnFocusLost() async {
  if (Platform.isWindows) {
    // 使用 BasicMessageChannel 监听窗口焦点变化
    const platform = BasicMessageChannel<ByteData?>(
        'com.assistant/clipboard/windowFocus',
        BinaryCodec());

    platform.setMessageHandler((ByteData? message) async {
      if (message != null) {
        // 收到焦点丢失消息，最小化窗口
        await windowManager.minimize();
      }
      return null;
    });
  }
}

class ClipboardAssistantApp extends StatefulWidget {
  final ClipboardService clipboardService;
  final TrayService trayService;

  const ClipboardAssistantApp({
    super.key,
    required this.clipboardService,
    required this.trayService,
  });

  @override
  State<ClipboardAssistantApp> createState() => _ClipboardAssistantAppState();
}

class _ClipboardAssistantAppState extends State<ClipboardAssistantApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Clipboard Assistant',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: MainShell(
        clipboardService: widget.clipboardService,
        trayService: widget.trayService,
      ),
    );
  }
}
