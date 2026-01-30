import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:styled_widget/styled_widget.dart';
import '../../../models/clipboard_item.dart';

/// 图片预览对话框
class ImagePreviewDialog extends StatelessWidget {
  final ClipboardItem item;
  final Uint8List imageBytes;
  final VoidCallback onCopyImage;
  final VoidCallback onDelete;

  const ImagePreviewDialog({
    super.key,
    required this.item,
    required this.imageBytes,
    required this.onCopyImage,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: [
        AppBar(
          title: const Text('图片预览'),
          actions: [
            IconButton(
              icon: const Icon(Icons.content_copy),
              onPressed: onCopyImage,
              tooltip: '复制图片',
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: onDelete,
              tooltip: '删除',
            ),
          ],
        ),
        InteractiveViewer(
          child: Image.memory(
            imageBytes,
            fit: BoxFit.contain,
          ),
        ).expanded(),
      ].toColumn(mainAxisSize: MainAxisSize.min).constrained(height: 500),
    );
  }

  static Future<void> show({
    required BuildContext context,
    required ClipboardItem item,
    required Uint8List imageBytes,
    required VoidCallback onCopyImage,
    required VoidCallback onDelete,
  }) {
    return showDialog(
      context: context,
      builder: (context) => ImagePreviewDialog(
        item: item,
        imageBytes: imageBytes,
        onCopyImage: onCopyImage,
        onDelete: onDelete,
      ),
    );
  }
}
