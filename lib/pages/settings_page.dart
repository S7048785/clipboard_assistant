import 'package:flutter/material.dart';
import '../services/clipboard_service.dart';
import '../theme/app_theme.dart';

/// 设置页面
class SettingsPage extends StatefulWidget {
  final ClipboardService clipboardService;

  const SettingsPage({super.key, required this.clipboardService});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  int _keepDays = 7;
  bool _isCleaning = false;

  @override
  void initState() {
    super.initState();
    _keepDays = widget.clipboardService.keepDays;
    widget.clipboardService.addListener(_onServiceUpdate);
  }

  @override
  void dispose() {
    widget.clipboardService.removeListener(_onServiceUpdate);
    super.dispose();
  }

  void _onServiceUpdate() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _setKeepDays(int days) async {
    await widget.clipboardService.setKeepDays(days);
    setState(() {
      _keepDays = days;
    });
  }

  Future<void> _cleanupExpiredImages() async {
    setState(() {
      _isCleaning = true;
    });

    await widget.clipboardService.cleanupExpiredImages();

    if (mounted) {
      setState(() {
        _isCleaning = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('已清理过期图片'),
          backgroundColor: AppTheme.lightBluePrimary,
        ),
      );
    }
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
            _buildKeepDaysCard(),
            const SizedBox(height: 16),
            _buildCleanupCard(),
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

  Widget _buildKeepDaysCard() {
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
              const Icon(Icons.image, color: AppTheme.lightBluePrimary),
              const SizedBox(width: 8),
              Text(
                '图片保留天数',
                style: AppTheme.textStyle(fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Slider(
                  value: _keepDays.toDouble(),
                  min: 1,
                  max: 30,
                  divisions: 29,
                  label: '$_keepDays 天',
                  onChanged: (value) => _setKeepDays(value.toInt()),
                  activeColor: AppTheme.lightBluePrimary,
                ),
              ),
              SizedBox(
                width: 50,
                child: Text(
                  '$_keepDays 天',
                  textAlign: TextAlign.center,
                  style: AppTheme.textStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          Text(
            '超过 $_keepDays 天的图片将被自动清理',
            style: AppTheme.textStyle(color: Colors.grey[600], fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildCleanupCard() {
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
              const Icon(Icons.cleaning_services, color: AppTheme.lightBluePrimary),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '清理过期图片',
                    style: AppTheme.textStyle(fontWeight: FontWeight.w500),
                  ),
                  Text(
                    '立即清理超过保留天数的图片',
                    style: AppTheme.textStyle(color: Colors.grey[600], fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
          const Spacer(),
          ElevatedButton.icon(
            onPressed: _isCleaning ? null : _cleanupExpiredImages,
            icon: _isCleaning
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.cleaning_services, size: 16),
            label: const Text('清理'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.lightBluePrimary,
              foregroundColor: Colors.white,
            ),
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
          Switch(
            value: false,
            onChanged: null,
            activeColor: AppTheme.lightBluePrimary,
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
