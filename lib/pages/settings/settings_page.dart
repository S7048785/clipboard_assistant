import 'dart:io';

import 'package:flutter/material.dart';
import '../../services/clipboard_service.dart';
import '../../services/settings_service.dart';
import '../../theme/app_theme.dart';
import 'widgets/storage_card.dart';
import 'widgets/storage_path_card.dart';
import 'widgets/auto_start_card.dart';
import 'widgets/clear_history_card.dart';
import 'widgets/directory_picker_dialog.dart';

/// 设置页面
class SettingsPage extends StatefulWidget {
  final ClipboardService clipboardService;

  const SettingsPage({super.key, required this.clipboardService});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final TextEditingController _storagePathController = TextEditingController();
  String _storagePathDisplay = '';

  @override
  void initState() {
    super.initState();
    widget.clipboardService.addListener(_onServiceUpdate);
    SettingsService.setOnStoragePathChanged(_onStoragePathChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadStoragePath().then((_) {
        if (mounted) setState(() {});
      });
    });
  }

  @override
  void dispose() {
    widget.clipboardService.removeListener(_onServiceUpdate);
    SettingsService.setOnStoragePathChanged(null);
    _storagePathController.dispose();
    super.dispose();
  }

  void _onStoragePathChanged() {
    widget.clipboardService.updateStorageInfo();
  }

  void _onServiceUpdate() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _loadStoragePath() async {
    final customPath = SettingsService.customStoragePath;
    if (customPath != null && customPath.isNotEmpty) {
      _storagePathDisplay = customPath;
    } else {
      _storagePathDisplay = await SettingsService.getDefaultConfigPath();
    }
    _storagePathController.text = customPath ?? '';
  }

  void _clearAllHistory() async {
    final confirm = await ConfirmClearDialog.show(context);
    if (confirm) {
      widget.clipboardService.clearAll();
    }
  }

  Future<void> _selectStoragePath() async {
    final directory = await showDirectoryPicker(
      context,
      initialDirectory: _storagePathController.text,
    );
    if (directory != null) {
      await SettingsService.setCustomStoragePath(directory.path);
      await _loadStoragePath();
      setState(() {});
    }
  }

  Future<Directory?> showDirectoryPicker(
    BuildContext context, {
    String? initialDirectory,
  }) async {
    return await showDialog<Directory>(
      context: context,
      builder: (context) => DirectoryPickerDialog(initialPath: initialDirectory),
    );
  }

  Future<void> _restoreDefaultPath() async {
    await SettingsService.setCustomStoragePath(null);
    await _loadStoragePath();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final currentStorage = widget.clipboardService.currentStorageBytes;
    const maxStorageMB = 500;
    final progress =
        (currentStorage / (maxStorageMB * 1024 * 1024)).clamp(0.0, 1.0);

    return Material(
      color: AppTheme.lightTheme.scaffoldBackgroundColor,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StorageCard(
              currentStorageBytes: currentStorage,
              progress: progress,
            ),
            const SizedBox(height: 16),
            StoragePathCard(
              storagePathDisplay: _storagePathDisplay,
              onSelectPath: _selectStoragePath,
              onRestoreDefault: _restoreDefaultPath,
            ),
            const SizedBox(height: 16),
            const AutoStartCard(),
            const SizedBox(height: 16),
            ClearHistoryCard(onClear: _clearAllHistory),
            const SizedBox(height: 24),
            Center(
              child: Text(
                'Clipboard Assistant v1.0.0',
                style:
                    AppTheme.textStyle(color: Colors.grey[400], fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
