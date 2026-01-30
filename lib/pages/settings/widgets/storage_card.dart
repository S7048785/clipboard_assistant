import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import '../../../theme/app_theme.dart';

/// 存储占用卡片组件
class StorageCard extends StatelessWidget {
  final int currentStorageBytes;
  final double progress;

  const StorageCard({
    super.key,
    required this.currentStorageBytes,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    const maxStorageMB = 500;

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
          const Gap(12),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: AppTheme.lightBlueSecondary.withOpacity(0.3),
            valueColor:
                const AlwaysStoppedAnimation<Color>(AppTheme.lightBluePrimary),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 8),
          Text(
            '${AppTheme.formatStorage(currentStorageBytes)} / $maxStorageMB MB',
            style: AppTheme.textStyle(color: Colors.grey[600], fontSize: 12),
          ),
        ],
      ),
    );
  }
}
