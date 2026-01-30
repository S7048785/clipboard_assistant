import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:styled_widget/styled_widget.dart';
import '../../../models/clipboard_item.dart';
import '../../../theme/app_theme.dart';
import 'clipboard_text_item.dart';
import 'clipboard_image_item.dart';

/// 剪切板列表组件
class ClipboardList extends StatelessWidget {
  final List<ClipboardItem> items;
  final String searchQuery;
  final Map<String, Uint8List> imageCache;
  final void Function(ClipboardItem) onItemTap;
  final void Function(ClipboardItem) onCopyText;
  final void Function(ClipboardItem) onShowImage;
  final void Function(String) onTogglePin;
  final void Function(String) onDelete;

  const ClipboardList({
    super.key,
    required this.items,
    required this.searchQuery,
    required this.imageCache,
    required this.onItemTap,
    required this.onCopyText,
    required this.onShowImage,
    required this.onTogglePin,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return <Widget>[
        Icon(
          Icons.content_paste,
          size: 48,
          color: AppTheme.lightBluePrimary.withAlpha(0x80),
        ),
        const Gap(16),
        Text(
          searchQuery.isEmpty ? '暂无剪切板记录' : '未找到匹配的内容',
          style: AppTheme.textStyle(color: Colors.grey[500]),
        )
      ].toColumn(mainAxisAlignment: MainAxisAlignment.center).center();
    }

    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final imageBytes = imageCache[item.id];

        return ClipboardListItem(
          item: item,
          imageBytes: imageBytes,
          onCopyText: () => onCopyText(item),
          onShowImage: () => onShowImage(item),
          onTogglePin: () => onTogglePin(item.id),
          onDelete: () => onDelete(item.id),
        )
            .animate(const Duration(milliseconds: 150), Curves.easeOut)
            .decorated(
                boxShadow: <BoxShadow>[
                  BoxShadow(color: Colors.grey.withAlpha(0x2F), blurRadius: 8)
                ])
            .padding(horizontal: 18, bottom: 8);
      },
    );
  }
}

/// 剪切板列表项组件
class ClipboardListItem extends StatelessWidget {
  final ClipboardItem item;
  final Uint8List? imageBytes;
  final VoidCallback onCopyText;
  final VoidCallback onShowImage;
  final VoidCallback onTogglePin;
  final VoidCallback onDelete;

  const ClipboardListItem({
    super.key,
    required this.item,
    required this.imageBytes,
    required this.onCopyText,
    required this.onShowImage,
    required this.onTogglePin,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (item.isImage) {
      return ClipboardImageItem(
        item: item,
        imageBytes: imageBytes,
        onTap: onShowImage,
        onTogglePin: onTogglePin,
        onDelete: onDelete,
      );
    }
    return ClipboardTextItem(
      item: item,
      onTap: onCopyText,
      onTogglePin: onTogglePin,
      onDelete: onDelete,
    );
  }
}
