import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:styled_widget/styled_widget.dart';
import '../../../models/clipboard_item.dart';
import '../../../theme/app_theme.dart';

/// 图片项组件
class ClipboardImageItem extends StatelessWidget {
  final ClipboardItem item;
  final Uint8List? imageBytes;
  final VoidCallback onTap;
  final VoidCallback onTogglePin;
  final VoidCallback onDelete;

  const ClipboardImageItem({
    super.key,
    required this.item,
    required this.imageBytes,
    required this.onTap,
    required this.onTogglePin,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return <Widget>[
      <Widget>[
        const Icon(Icons.image, size: 18, color: AppTheme.lightBluePrimary),
        const Gap(8),
        Text(
          '图片',
          style: AppTheme.textStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        const Gap(8),
        if (item.isPinned)
          const Icon(Icons.push_pin, size: 14, color: AppTheme.lightBluePrimary),
      ].toRow(),
      const Gap(8),
      Styled.widget(
        child: imageBytes != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.memory(
                  imageBytes!,
                  fit: BoxFit.cover,
                ),
              )
            : const Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
      )
          .decorated(boxShadow: <BoxShadow>[
            BoxShadow(color: Colors.grey.withAlpha(0x2F), blurRadius: 8)
          ])
          .constrained(width: double.infinity, height: 100),
      <Widget>[
        Text(
          item.getRelativeTime(),
          style: AppTheme.textStyle(fontSize: 11, color: Colors.grey[500]),
        ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, size: 18, color: Colors.grey),
          padding: EdgeInsets.zero,
          offset: const Offset(0, 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          onSelected: (value) {
            if (value == 'pin') {
              onTogglePin();
            } else if (value == 'delete') {
              onDelete();
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'pin',
              child: Row(
                children: [
                  Icon(
                    item.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                    size: 18,
                    color: AppTheme.lightBluePrimary,
                  ),
                  const SizedBox(width: 8),
                  Text(item.isPinned ? '取消置顶' : '置顶'),
                ],
              ),
            ),
            const PopupMenuDivider(),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, size: 18, color: Colors.red),
                  SizedBox(width: 8),
                  Text('删除', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
        )
      ].toRow(mainAxisAlignment: MainAxisAlignment.spaceBetween),
    ]
        .toColumn(mainAxisAlignment: MainAxisAlignment.start)
        .padding(all: 10)
        .ripple(splashColor: Colors.grey.shade200, hoverColor: Colors.grey.shade100)
        .backgroundColor(Colors.white)
        .clipRRect(all: 8)
        .gestures(onTap: onTap);
  }
}
