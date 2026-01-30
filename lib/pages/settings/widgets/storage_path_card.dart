import 'package:flutter/material.dart';
import '../../../services/settings_service.dart';
import '../../../theme/app_theme.dart';

/// 存储路径卡片组件
class StoragePathCard extends StatefulWidget {
  final String storagePathDisplay;
  final VoidCallback onSelectPath;
  final VoidCallback onRestoreDefault;

  const StoragePathCard({
    super.key,
    required this.storagePathDisplay,
    required this.onSelectPath,
    required this.onRestoreDefault,
  });

  @override
  State<StoragePathCard> createState() => _StoragePathCardState();
}

class _StoragePathCardState extends State<StoragePathCard> {
  @override
  Widget build(BuildContext context) {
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
              widget.storagePathDisplay,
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
                  onPressed: widget.onSelectPath,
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
                  onPressed: widget.onRestoreDefault,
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
}
