import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';

/// 开机自启卡片组件
class AutoStartCard extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;

  const AutoStartCard({
    super.key,
    this.value = false,
    this.onChanged,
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
              const Icon(Icons.power_settings_new,
                  color: AppTheme.lightBluePrimary),
              const SizedBox(width: 8),
              Text(
                '开机自启',
                style: AppTheme.textStyle(fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const Spacer(),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppTheme.lightBluePrimary,
          ),
        ],
      ),
    );
  }
}
