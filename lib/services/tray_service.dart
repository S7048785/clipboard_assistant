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
    await trayManager.setToolTip('剪切板竹助手');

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

  // ========== TrayListener ==========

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
