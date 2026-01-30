import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';

/// 清除历史记录卡片组件
class ClearHistoryCard extends StatelessWidget {
  final VoidCallback onClear;

  const ClearHistoryCard({
    super.key,
    required this.onClear,
  });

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
            onPressed: onClear,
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

/// 确认清除对话框
class ConfirmClearDialog extends StatelessWidget {
  const ConfirmClearDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('确认清除'),
      content: const Text('确定要清除所有剪切板历史记录吗？'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('取消'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('确定', style: TextStyle(color: Colors.red)),
        ),
      ],
    );
  }

  static Future<bool> show(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => const ConfirmClearDialog(),
    );
    return result ?? false;
  }
}
