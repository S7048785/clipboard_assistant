import 'dart:io';
import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';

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
          onPressed: _validateAndConfirm,
          child: const Text('确定'),
        ),
      ],
    );
  }

  void _validateAndConfirm() {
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
  }
}
