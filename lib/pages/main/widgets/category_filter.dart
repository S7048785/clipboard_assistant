import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:styled_widget/styled_widget.dart';
import '../../../theme/app_theme.dart';

/// 分类类型
enum ClipboardCategory { all, text, image }

/// 分类筛选栏组件
class CategoryFilter extends StatelessWidget {
  final ClipboardCategory selectedCategory;
  final ValueChanged<ClipboardCategory> onCategorySelected;

  const CategoryFilter({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    return <Widget>[
      _buildCategoryChip('全部', ClipboardCategory.all),
      const Gap(8),
      _buildCategoryChip('文本', ClipboardCategory.text),
      const Gap(8),
      _buildCategoryChip('图片', ClipboardCategory.image)
    ].toRow().padding(horizontal: 12, vertical: 8).backgroundColor(Colors.white);
  }

  Widget _buildCategoryChip(String label, ClipboardCategory category) {
    final isSelected = selectedCategory == category;
    return Expanded(
      child: GestureDetector(
        onTap: () => onCategorySelected(category),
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
}
