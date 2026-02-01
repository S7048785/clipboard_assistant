import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:launch_at_startup/launch_at_startup.dart';
import 'package:styled_widget/styled_widget.dart';
import '../../../theme/app_theme.dart';

/// 开机自启卡片组件
class AutoStartCard extends StatefulWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;

  const AutoStartCard({
    super.key,
    this.value = false,
    this.onChanged,
  });


  @override
  State<AutoStartCard> createState() => _AutoStartCardState();
}

class _AutoStartCardState extends State<AutoStartCard> {
  bool _value = false;

  @override
  void initState() {
    super.initState();
    _value = widget.value;
  }
  Future<void> _checkStatus() async {
    final isEnabled = await launchAtStartup.isEnabled();
    print('isEnabled: $isEnabled');
    setState(() {
      _value = isEnabled;
    });
  }

  Future<void> _toggleStartup(bool enable) async {
    if (enable) {
      await launchAtStartup.enable();
    } else {
      await launchAtStartup.disable();
    }
    await _checkStatus();
  }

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
        value: _value,
        onChanged: (value) => _toggleStartup(value),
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
