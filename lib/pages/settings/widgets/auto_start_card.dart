import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:styled_widget/styled_widget.dart';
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
    return  [
      [
        const Icon(Icons.power_settings_new,
            color: AppTheme.lightBluePrimary),
        const Gap(8),
        Text(
          '开机自启',
          style: AppTheme.textStyle(fontWeight: FontWeight.w500),
        ),
      ].toRow(),
      const Spacer(),
      Switch(
        value: value,
        onChanged: onChanged,
        activeThumbColor: AppTheme.lightBluePrimary,
      ),
    ].toRow().padding(all: 16).decorated(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [
      BoxShadow(
        color: AppTheme.lightBluePrimary.withAlpha(0x19), // 转十六进制
        blurRadius: 8,
      ),
    ]);
  }
}
