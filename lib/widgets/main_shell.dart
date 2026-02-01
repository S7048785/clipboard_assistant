import 'package:clipboard_assistant/pages/main/main_page.dart';
import 'package:clipboard_assistant/pages/settings/settings_page.dart';
import 'package:clipboard_assistant/services/clipboard_service.dart';
import 'package:clipboard_assistant/services/tray_service.dart';
import 'package:clipboard_assistant/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:styled_widget/styled_widget.dart';
import 'package:window_manager/window_manager.dart';

class MainShell extends StatefulWidget {
  final ClipboardService clipboardService;

  const MainShell(
      {super.key,
      required this.clipboardService,
      required TrayService trayService});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with WindowListener {
  bool _isSettingsPage = false;
  bool _showSearch = false;
  final PageController _pageController = PageController(initialPage: 0);

  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    widget.clipboardService.dispose();
    super.dispose();
  }

  @override
  void onWindowClose() {
    windowManager.hide();
  }

  void _toggleSearch() {
    setState(() {
      _showSearch = !_showSearch;
      // 切换到主页面时显示搜索
      if (_showSearch && _isSettingsPage) {
        _isSettingsPage = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return <Widget>[
      // 自定义标题栏
      _buildCustomTitleBar(),
      // 内容区域
      PageView(
        controller: _pageController,
        children: [
          MainPage(
            clipboardService: widget.clipboardService,
            showSearch: _showSearch,
          ),
          SettingsPage(clipboardService: widget.clipboardService)
        ],
      ).expanded()
    ].toColumn().clipRRect(all: 15);
  }

  /// 构建自定义标题栏
  Widget _buildCustomTitleBar() {
    return <Widget>[
      // 标题
      Text(
        _isSettingsPage ? '设置' : '剪切板助手',
        style: const TextStyle(
          fontFamily: 'Microsoft YaHei',
          fontFamilyFallback: ['Microsoft YaHei', 'sans-serif'],
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w600,
          decoration: TextDecoration.none,
        ),
      ).expanded(),
      // 搜索按钮
      IconButton(
        icon: Icon(
          _showSearch ? Icons.search_off : Icons.search,
          color: Colors.white,
          size: 18,
        ),
        onPressed: _toggleSearch,
        constraints: const BoxConstraints.tightFor(width: 36, height: 36),
        padding: EdgeInsets.zero,
        focusColor: Colors.transparent,
        hoverColor: Colors.white.withAlpha(0x19),
        highlightColor: Colors.white.withAlpha(0x33),
        splashColor: Colors.white.withAlpha(0x4c),
      ),
      // 设置按钮
      IconButton(
        icon: Icon(
          _isSettingsPage ? Icons.arrow_back : Icons.settings,
          color: Colors.white,
          size: 18,
        ),
        onPressed: () {
          setState(() {
            _isSettingsPage = !_isSettingsPage;
          });
          _pageController.animateToPage(
            _isSettingsPage ? 0 : 1,
            duration: 300.ms,
            curve: Curves.easeInOut,
          );
        },
        constraints: const BoxConstraints.tightFor(width: 36, height: 36),
        padding: EdgeInsets.zero,
        focusColor: Colors.transparent,
        hoverColor: Colors.white.withAlpha(0x1F),
        highlightColor: Colors.white.withAlpha(0x3F),
        splashColor: Colors.white.withAlpha(0x5F),
      )
    ]
        .toRow()
        .padding(vertical: 8, horizontal: 16)
        .decorated(
            color: AppTheme.lightBluePrimary,
            border: Border.all(color: Colors.transparent, width: 0))
        .gestures(onPanStart: (details) {
      windowManager.startDragging();
    });
  }
}
