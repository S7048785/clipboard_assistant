import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';

/// 搜索栏组件
class TextSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const TextSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      color: Colors.white,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        decoration: InputDecoration(
          isDense: true,
          hintText: '搜索剪切内容...',
          hintStyle: const TextStyle(fontSize: 14),
          prefixIcon:
              const Icon(Icons.search, color: AppTheme.lightBluePrimary),
          filled: true,
          fillColor: AppTheme.lightBlueSecondary.withOpacity(0.2),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        ),
      ),
    );
  }
}
