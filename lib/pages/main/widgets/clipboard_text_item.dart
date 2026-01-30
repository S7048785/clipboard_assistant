import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:styled_widget/styled_widget.dart';
import '../../../models/clipboard_item.dart';
import '../../../theme/app_theme.dart';

/// 文本项组件
class ClipboardTextItem extends StatelessWidget {
  final ClipboardItem item;
  final VoidCallback onTap;
  final VoidCallback onTogglePin;
  final VoidCallback onDelete;

  const ClipboardTextItem({
    super.key,
    required this.item,
    required this.onTap,
    required this.onTogglePin,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final displayContent = item.content.length > 70
        ? '${item.content.substring(0, 70)}...'
        : item.content;

    return <Widget>[
      <Widget>[
        <Widget>[
          const Icon(Icons.text_snippet,
              size: 18, color: AppTheme.lightBluePrimary),
          Text(
            displayContent,
            style: AppTheme.textStyle(
              fontSize: 13,
              color: Colors.black87,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ).expanded(),
          if (item.isPinned)
            const Icon(Icons.push_pin,
                size: 14, color: AppTheme.lightBluePrimary)
        ].toRow(crossAxisAlignment: CrossAxisAlignment.start),
        const Gap(8),
        Text(
          item.getRelativeTime(),
          style: AppTheme.textStyle(fontSize: 11, color: Colors.grey[500]),
        ),
      ].toColumn(crossAxisAlignment: CrossAxisAlignment.start).expanded(),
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
          PopupMenuItem(
            value: 'delete',
            child: Row(
              children: [
                const Icon(Icons.delete, size: 18, color: Colors.red),
                const SizedBox(width: 8),
                const Text('删除', style: TextStyle(color: Colors.red)),
              ],
            ),
          ),
        ],
      ),
    ]
        .toRow(mainAxisAlignment: MainAxisAlignment.spaceBetween)
        .padding(all: 10)
        .ripple(splashColor: Colors.grey.shade200, hoverColor: Colors.grey.shade100)
        .backgroundColor(Colors.white)
        .clipRRect(all: 8)
        .gestures(onTap: onTap);
  }
}
