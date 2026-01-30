import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';
import 'package:styled_widget/styled_widget.dart';
import '../models/clipboard_item.dart';
import '../services/clipboard_service.dart';
import '../theme/app_theme.dart';

/// 分类类型
enum ClipboardCategory { all, text, image }

/// 主页面 - 剪切板历史列表
class MainPage extends StatefulWidget {
  final ClipboardService clipboardService;
  final bool showSearch;

  const MainPage({
    super.key,
    required this.clipboardService,
    required this.showSearch,
  });

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  ClipboardCategory _selectedCategory = ClipboardCategory.all;
  final Map<String, Uint8List> _imageCache = {};

  @override
  void initState() {
    super.initState();
    widget.clipboardService.addListener(_onServiceUpdate);
    _preloadImages();
  }

  @override
  void dispose() {
    _searchController.dispose();
    widget.clipboardService.removeListener(_onServiceUpdate);
    _imageCache.clear();
    super.dispose();
  }

  void _onServiceUpdate() {
    if (mounted) {
      setState(() {});
      _preloadImages();
    }
  }

  void _preloadImages() {
    for (final item in widget.clipboardService.items) {
      if (item.isImage && !_imageCache.containsKey(item.id)) {
        _loadImage(item.id);
      }
    }
  }

  Future<void> _loadImage(String id) async {
    final bytes = await widget.clipboardService.loadImage(id);
    if (bytes != null && mounted) {
      setState(() {
        _imageCache[id] = bytes;
      });
    }
  }

  List<ClipboardItem> get _filteredItems {
    List<ClipboardItem> items;

    // 先按搜索筛选
    if (_searchQuery.isEmpty) {
      items = widget.clipboardService.items;
    } else {
      items = widget.clipboardService.search(_searchQuery);
    }

    // 再按分类筛选
    switch (_selectedCategory) {
      case ClipboardCategory.all:
        return items;
      case ClipboardCategory.text:
        return items.where((item) => !item.isImage).toList();
      case ClipboardCategory.image:
        return items.where((item) => item.isImage).toList();
    }
  }

  Future<void> _copyToClipboard(String content) async {
    print('Copying to clipboard: $content');
    await widget.clipboardService.copyToClipboard(content);
  }

  void _togglePin(String id) {
    widget.clipboardService.togglePin(id);
  }

  void _deleteItem(String id) {
    widget.clipboardService.deleteItem(id);
    _imageCache.remove(id);
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredItems;

    return Material(
      color: AppTheme.lightTheme.scaffoldBackgroundColor,
      child: <Widget>[
        // 分类筛选栏
        _buildCategoryFilter(),
        // 搜索框（根据状态显示/隐藏）
        if (widget.showSearch) _buildSearchBar(),
        // 历史记录列表
        _buildClipboardList(items).padding(vertical: 12).expanded()
      ].toColumn(),
    );
  }

  /// 构建分类筛选栏
  Widget _buildCategoryFilter() {
    return <Widget>[
      _buildCategoryChip('全部', ClipboardCategory.all),
      const Gap(8),
      _buildCategoryChip('文本', ClipboardCategory.text),
      const Gap(8),
      _buildCategoryChip('图片', ClipboardCategory.image)
    ].toRow().padding(horizontal: 12, vertical: 8).backgroundColor(Colors.white);
  }

  /// 构建分类标签
  Widget _buildCategoryChip(String label, ClipboardCategory category) {
    final isSelected = _selectedCategory == category;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedCategory = category;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? AppTheme.lightBluePrimary
                : AppTheme.lightBlueSecondary.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : AppTheme.lightBluePrimary,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  /// 构建搜索栏
  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(12),
      color: Colors.white,
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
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

  /// 构建剪切板列表
  Widget _buildClipboardList(List<ClipboardItem> items) {
    if (items.isEmpty) {
      return <Widget>[
        Icon(
          Icons.content_paste,
          size: 48,
          color: AppTheme.lightBluePrimary.withAlpha(0x80),
        ),
        const SizedBox(height: 16),
        Text(
          _searchQuery.isEmpty ? '暂无剪切板记录' : '未找到匹配的内容',
          style: AppTheme.textStyle(color: Colors.grey[500]),
        )
      ].toColumn(mainAxisAlignment: MainAxisAlignment.center).center();
    }

    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return _buildClipboardItem(item)
            .animate(const Duration(milliseconds: 150), Curves.easeOut)
            .decorated(boxShadow: <BoxShadow>[BoxShadow(color: Colors.grey.withAlpha(0x2F), blurRadius: 8)])
            .padding(horizontal: 18, bottom: 8);
      },
    );
  }

  /// 构建剪切板项
  Widget _buildClipboardItem(ClipboardItem item) {
    if (item.isImage) {
      return _buildImageItem(item).gestures(onTap: () => _showFullImage(item));
    }
    return _buildTextItem(item).gestures(onTap: () => _copyToClipboard(item.content));
  }

  /// 构建文本项
  Widget _buildTextItem(ClipboardItem item) {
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

      // 更多按钮
      PopupMenuButton<String>(
        icon: const Icon(Icons.more_vert, size: 18, color: Colors.grey),
        padding: EdgeInsets.zero,
        offset: const Offset(0, 8),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8)),
        onSelected: (value) {
          if (value == 'copy') {
            _copyToClipboard(item.content);
          } else if (value == 'pin') {
            _togglePin(item.id);
          } else if (value == 'delete') {
            _deleteItem(item.id);
          }
        },
        itemBuilder: (context) => [
          PopupMenuItem(
            value: 'pin',
            child: Row(
              children: [
                Icon(
                  item.isPinned
                      ? Icons.push_pin
                      : Icons.push_pin_outlined,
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
      ),
    ]
        .toRow(mainAxisAlignment: MainAxisAlignment.spaceBetween)
        .padding(all: 10)
        .ripple(splashColor: Colors.grey.shade200, hoverColor: Colors.grey.shade100)
        .backgroundColor(Colors.white)
        .clipRRect(all: 8);
  }

  /// 构建图片项
  Widget _buildImageItem(ClipboardItem item) {
    final imageBytes = _imageCache[item.id];

    return <Widget>[
      <Widget>[
        const Icon(Icons.image,
            size: 18, color: AppTheme.lightBluePrimary),
        const Gap(8),
        Text(
          '图片',
          style: AppTheme.textStyle(
              fontSize: 12, color: Colors.grey[600]),
        ),
        const Gap(8),
        if (item.isPinned)
          const Icon(Icons.push_pin,
              size: 14, color: AppTheme.lightBluePrimary),
      ].toRow(),
      const Gap(8),
      // 图片缩略图
      Styled.widget(child: imageBytes != null
          ? ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.memory(
          imageBytes,
          fit: BoxFit.cover,
        ),
      )
          : const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      )).decorated(boxShadow: <BoxShadow>[BoxShadow(color: Colors.grey.withAlpha(0x2F), blurRadius: 8)]).constrained(width: double.infinity, height: 100),
      <Widget>[
        Text(
          item.getRelativeTime(),
          style: AppTheme.textStyle(
              fontSize: 11, color: Colors.grey[500]),
        ),
        // 更多按钮
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert,
              size: 18, color: Colors.grey),
          padding: EdgeInsets.zero,
          offset: const Offset(0, 8),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8)),
          onSelected: (value) {
            if (value == 'pin') {
              _togglePin(item.id);
            } else if (value == 'delete') {
              _deleteItem(item.id);
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'pin',
              child: Row(
                children: [
                  Icon(
                    item.isPinned
                        ? Icons.push_pin
                        : Icons.push_pin_outlined,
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
    ].toColumn(mainAxisAlignment: MainAxisAlignment.start).padding(all: 10)
        .ripple(splashColor: Colors.grey.shade200, hoverColor: Colors.grey.shade100)
        .backgroundColor(Colors.white);
  }

  void _showFullImage(ClipboardItem item) {
    final imageBytes = _imageCache[item.id];
    if (imageBytes == null) return;

    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 500),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppBar(
                title: const Text('图片预览'),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.content_copy),
                    onPressed: () {
                      Navigator.pop(context);
                      _copyImageToClipboard(item);
                    },
                    tooltip: '复制图片',
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () {
                      Navigator.pop(context);
                      _deleteItem(item.id);
                    },
                    tooltip: '删除',
                  ),
                ],
              ),
              Expanded(
                child: InteractiveViewer(
                  child: Image.memory(
                    imageBytes,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _copyImageToClipboard(ClipboardItem item) async {
    final imageBytes = _imageCache[item.id];
    if (imageBytes == null) return;

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('图片复制功能需要额外配置'),
          backgroundColor: AppTheme.lightBluePrimary,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }
}
