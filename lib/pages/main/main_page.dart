import 'dart:typed_data';
import 'package:clipboard_assistant/pages/main/widgets/search_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:styled_widget/styled_widget.dart';

import 'package:flutter_animate/flutter_animate.dart';
import '../../models/clipboard_item.dart';
import '../../services/clipboard_service.dart';
import '../../theme/app_theme.dart';
import 'widgets/category_filter.dart';
import 'widgets/clipboard_list.dart';
import 'widgets/image_preview_dialog.dart';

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

    if (_searchQuery.isEmpty) {
      items = widget.clipboardService.items;
    } else {
      items = widget.clipboardService.search(_searchQuery);
    }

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
    await widget.clipboardService.copyToClipboard(content);
  }

  Future<void> _copyImageToClipboard(ClipboardItem item) async {
    final bytes = _imageCache[item.id];
    if (bytes != null) {
      await widget.clipboardService.copyImageToClipboard(bytes);
    }
  }

  void _togglePin(String id) {
    widget.clipboardService.togglePin(id);
  }

  void _deleteItem(String id) {
    widget.clipboardService.deleteItem(id);
    _imageCache.remove(id);
  }

  void _showFullImage(ClipboardItem item) {
    final imageBytes = _imageCache[item.id];
    if (imageBytes == null) return;

    ImagePreviewDialog.show(
      context: context,
      item: item,
      imageBytes: imageBytes,
      onCopyImage: () => _copyImageToClipboard(item),
      onDelete: () {
        Navigator.pop(context);
        _deleteItem(item.id);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredItems;

    return Material(
      color: AppTheme.lightTheme.scaffoldBackgroundColor,
      child: <Widget>[
        CategoryFilter(
          selectedCategory: _selectedCategory,
          onCategorySelected: (category) {
            setState(() {
              _selectedCategory = category;
            });
          },
        ),
        if (widget.showSearch)
          AnimateWidgetExtensions(TextSearchBar(
            controller: _searchController,
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
          )).animate(effects: [
            const FadeEffect(curve: Curves.easeInOut),
            const MoveEffect(duration: Duration(milliseconds: 200))
          ]),
        ClipboardList(
          items: items,
          searchQuery: _searchQuery,
          imageCache: _imageCache,
          onItemTap: (item) {},
          onCopyText: (item) => _copyToClipboard(item.content),
          onShowImage: _showFullImage,
          onTogglePin: _togglePin,
          onDelete: _deleteItem,
        ).padding(vertical: 12).expanded()
      ].toColumn(crossAxisAlignment: CrossAxisAlignment.start),
    );
  }
}
