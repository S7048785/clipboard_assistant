import 'dart:io';
import 'package:flutter/material.dart';
import '../services/clipboard_service.dart';
import '../services/settings_service.dart';
import '../theme/app_theme.dart';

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
    // 注册存储路径变化监听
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

  void _clearAllHistory() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认清除'),
        content: const Text('确定要清除所有剪切板历史记录吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              widget.clipboardService.clearAll();
              Navigator.pop(context);
            },
            child: const Text('确定', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _selectStoragePath() async {
    final directory = await showDirectoryPicker(
      context,
      initialDirectory: _storagePathController.text,
    );
    if (directory != null) {
      await SettingsService.setCustomStoragePath(directory.path);
      await _loadStoragePath();
      setState(() {
      });
    }
  }

  Future<Directory?> showDirectoryPicker(BuildContext context, {String? initialDirectory}) async {
    return await showDialog<Directory>(
      context: context,
      builder: (context) => DirectoryPickerDialog(initialPath: initialDirectory),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentStorage = widget.clipboardService.currentStorageBytes;
    const maxStorageMB = 500;
    final progress = (currentStorage / (maxStorageMB * 1024 * 1024)).clamp(0.0, 1.0);

    return Material(
      color: AppTheme.lightTheme.scaffoldBackgroundColor,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStorageCard(currentStorage, progress, maxStorageMB),
            const SizedBox(height: 16),
            _buildStoragePathCard(),
            const SizedBox(height: 16),
            _buildAutoStartCard(),
            const SizedBox(height: 16),
            _buildClearHistoryCard(),
            const SizedBox(height: 24),
            Center(
              child: Text(
                'Clipboard Assistant v1.0.0',
                style: AppTheme.textStyle(color: Colors.grey[400], fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStorageCard(int currentStorage, double progress, int maxStorageMB) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppTheme.lightBluePrimary.withOpacity(0.1),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.storage, color: AppTheme.lightBluePrimary),
              const SizedBox(width: 8),
              Text(
                '存储占用',
                style: AppTheme.textStyle(fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: AppTheme.lightBlueSecondary.withOpacity(0.3),
            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.lightBluePrimary),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 8),
          Text(
            '${AppTheme.formatStorage(currentStorage)} / $maxStorageMB MB',
            style: AppTheme.textStyle(color: Colors.grey[600], fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildStoragePathCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppTheme.lightBluePrimary.withOpacity(0.1),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.folder, color: AppTheme.lightBluePrimary),
              const SizedBox(width: 8),
              Text(
                '存储路径',
                style: AppTheme.textStyle(fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.lightBlueSecondary.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _storagePathDisplay,
              style: AppTheme.textStyle(fontSize: 12, color: Colors.grey[700]),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              SizedBox(
                width: 100,
                child: OutlinedButton.icon(
                  onPressed: _selectStoragePath,
                  icon: const Icon(Icons.folder_open, size: 14),
                  label: const Text('选择', style: TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.lightBluePrimary,
                    side: const BorderSide(color: AppTheme.lightBluePrimary),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
              SizedBox(
                width: 70,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await SettingsService.setCustomStoragePath(null);
                    await _loadStoragePath();
                    setState(() {});
                  },
                  icon: const Icon(Icons.restore, size: 14),
                  label: const Text('默认', style: TextStyle(fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.lightBlueSecondary,
                    foregroundColor: AppTheme.lightBluePrimary,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
              SizedBox(
                width: 70,
                child: ElevatedButton.icon(
                  onPressed: () => SettingsService.openStorageFolder(),
                  icon: const Icon(Icons.open_in_new, size: 14),
                  label: const Text('打开', style: TextStyle(fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAutoStartCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppTheme.lightBluePrimary.withOpacity(0.1),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        children: [
          Row(
            children: [
              const Icon(Icons.power_settings_new, color: AppTheme.lightBluePrimary),
              const SizedBox(width: 8),
              Text(
                '开机自启',
                style: AppTheme.textStyle(fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const Spacer(),
          const Switch(
            value: false,
            onChanged: null,
            activeThumbColor: AppTheme.lightBluePrimary,
          ),
        ],
      ),
    );
  }

  Widget _buildClearHistoryCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppTheme.lightBluePrimary.withOpacity(0.1),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        children: [
          Row(
            children: [
              const Icon(Icons.delete_sweep, color: Colors.red),
              const SizedBox(width: 8),
              Text(
                '清除历史记录',
                style: AppTheme.textStyle(fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const Spacer(),
          ElevatedButton.icon(
            onPressed: _clearAllHistory,
            icon: const Icon(Icons.delete, size: 16),
            label: const Text('清除'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

/// 目录选择对话框
class DirectoryPickerDialog extends StatefulWidget {
  final String? initialPath;

  const DirectoryPickerDialog({super.key, this.initialPath});

  @override
  State<DirectoryPickerDialog> createState() => _DirectoryPickerDialogState();
}

class _DirectoryPickerDialogState extends State<DirectoryPickerDialog> {
  late TextEditingController _pathController;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _pathController = TextEditingController(text: widget.initialPath ?? '');
  }

  @override
  void dispose() {
    _pathController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('选择存储路径'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _pathController,
              decoration: InputDecoration(
                labelText: '文件夹路径',
                hintText: '例如: D:\\MyClipboard',
                errorText: _errorMessage,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '选择或输入自定义存储路径',
              style: AppTheme.textStyle(fontSize: 12, color: Colors.grey[500]),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        ElevatedButton(
          onPressed: () {
            final path = _pathController.text.trim();
            if (path.isEmpty) {
              setState(() {
                _errorMessage = '路径不能为空';
              });
              return;
            }
            final directory = Directory(path);
            if (!directory.existsSync()) {
              setState(() {
                _errorMessage = '文件夹不存在';
              });
              return;
            }
            Navigator.pop(context, directory);
          },
          child: const Text('确定'),
        ),
      ],
    );
  }
}
