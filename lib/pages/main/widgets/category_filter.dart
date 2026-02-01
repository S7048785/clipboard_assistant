import 'package:flutter/material.dart';
import 'package:styled_widget/styled_widget.dart';

/// 分类类型
enum ClipboardCategory { all, text, image }

extension ClipboardCategoryExtension on ClipboardCategory {
  int get index {
    switch (this) {
      case ClipboardCategory.all:
        return 0;
      case ClipboardCategory.text:
        return 1;
      case ClipboardCategory.image:
        return 2;
    }
  }

  static ClipboardCategory fromIndex(int index) {
    switch (index) {
      case 0:
        return ClipboardCategory.all;
      case 1:
        return ClipboardCategory.text;
      case 2:
        return ClipboardCategory.image;
      default:
        return ClipboardCategory.all;
    }
  }
}

/// 分类筛选栏组件 (MD3 TabBar)
class CategoryFilter extends StatefulWidget {
  final ClipboardCategory selectedCategory;
  final ValueChanged<ClipboardCategory> onCategorySelected;

  const CategoryFilter({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  State<CategoryFilter> createState() => _CategoryFilterState();
}

class _CategoryFilterState extends State<CategoryFilter>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 3,
      vsync: this,
    );
    _tabController.index = widget.selectedCategory.index;
  }

  @override
  void didUpdateWidget(CategoryFilter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedCategory != widget.selectedCategory) {
      _tabController.index = widget.selectedCategory.index;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return TabBar(
      controller: _tabController,
      tabs: const [
        Tab(text: '全部'),
        Tab(text: '文本'),
        Tab(text: '图片'),
      ],
      onTap: (index) {
        widget.onCategorySelected(ClipboardCategoryExtension.fromIndex(index));
      },
      labelColor: colorScheme.onPrimaryContainer,
      unselectedLabelColor: colorScheme.onSurfaceVariant,
      labelStyle: theme.textTheme.labelLarge,
      unselectedLabelStyle: theme.textTheme.labelLarge,
      indicatorColor: colorScheme.primaryContainer,
      indicatorSize: TabBarIndicatorSize.label,
      dividerColor: Colors.transparent,
      overlayColor: WidgetStateProperty.resolveWith<Color?>(
        (states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primaryContainer.withAlpha(0x4D);
          }
          return colorScheme.onSurfaceVariant.withAlpha(0x1F);
        },
      ),
      splashBorderRadius: BorderRadius.circular(8),
    ).backgroundColor(Colors.white);
  }
}
