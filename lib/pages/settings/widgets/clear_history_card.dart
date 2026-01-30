import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:styled_widget/styled_widget.dart';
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
    return [
      [
        const Icon(Icons.delete_sweep, color: Colors.red),
        const Gap(8),
        Text(
          '清除历史记录',
          style: AppTheme.textStyle(fontWeight: FontWeight.w500),
        ),
      ].toRow(),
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
    ].toRow().padding(all: 16).decorated(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [
      BoxShadow(
        color: AppTheme.lightBluePrimary.withAlpha(0x19),
        blurRadius: 8,
      ),
    ]);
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
