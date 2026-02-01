import 'dart:io';
import 'package:flutter/material.dart';

/// 应用主题配置
class AppTheme {
  // 淡蓝主题色
  static const Color lightBluePrimary = Color(0xFF87CEEB);
  static const Color lightBlueSecondary = Color(0xFFB0E0E6);
  static const Color lightBlueAccent = Color(0xFF00BFFF);
  static const Color lightBlueBackground = Color(0xFFE6F7FF);
  static const Color lightBlueForeground = Color(0xff0c6780);


  // 系统字体列表（优先级从高到低）
  static const List<String> fontFamilies = [
    'Microsoft YaHei', // 微软雅黑 (Windows)
    'PingFang SC',     // 苹方 (Mac)
    'Noto Sans SC',    // 思源黑体 (Linux)
    'WenQuanYi Micro Hei', // 文泉驿
    'SimHei',          // 黑体
    'sans-serif',      // 系统默认
  ];

  // 获取平台首选字体
  static String get defaultFontFamily {
    if (Platform.isWindows) return 'Microsoft YaHei';
    if (Platform.isMacOS) return 'PingFang SC';
    if (Platform.isLinux) return 'Noto Sans SC';
    return 'sans-serif';
  }

  // 构建文字样式
  static TextStyle textStyle({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.normal,
    Color? color,
    double? height,
  }) {
    return TextStyle(
      fontFamily: defaultFontFamily,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      // 确保中文显示清晰
      fontFamilyFallback: const ['sans-serif'],
    );
  }

  /// 浅色主题
  static ThemeData lightTheme = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: lightBluePrimary,
      primary: lightBluePrimary,
      secondary: lightBlueSecondary,
      surface: Colors.white,
    ),
    scaffoldBackgroundColor: const Color(0xffeff6ff),
    useMaterial3: true,
    // 全局文字样式
    textTheme: TextTheme(
      bodyMedium: textStyle(color: Colors.black87),
      bodySmall: textStyle(color: Colors.black54, fontSize: 12),
      titleMedium: textStyle(fontSize: 16, fontWeight: FontWeight.w500),
      labelLarge: textStyle(fontSize: 14, fontWeight: FontWeight.w500),
    ),
    // Material 组件文字样式
    appBarTheme: const AppBarTheme(
      backgroundColor: lightBluePrimary,
      foregroundColor: Colors.white,
      elevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: 'Microsoft YaHei',
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: Colors.white,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: lightBluePrimary,
        foregroundColor: Colors.white,
        textStyle: const TextStyle(
          fontFamily: 'Microsoft YaHei',
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: lightBluePrimary,
      foregroundColor: Colors.white,
    ),
    // switchTheme: SwitchThemeData(
    //   // 开关按钮颜色
    //   thumbColor: WidgetStateProperty.all(lightBluePrimary),
    //   // 开关轨道颜色
    //   trackColor: WidgetStateProperty.all(lightBlueSecondary),
    //   // 开关按钮选中颜色
    //
    // ),
    // 移除输入框焦点边框颜色
    focusColor: Colors.transparent,
    hoverColor: Colors.transparent,
    highlightColor: Colors.transparent,
    splashColor: Colors.transparent,
  );

  /// 获取存储格式化字符串
  static String formatStorage(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
