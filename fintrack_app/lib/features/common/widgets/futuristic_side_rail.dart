import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

class FuturisticSideRail extends StatelessWidget {
  const FuturisticSideRail({
    super.key,
    required this.selectedIndex,
    required this.items,
    required this.onChanged,
  });

  final int selectedIndex;
  final List<FuturisticSideRailItem> items;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 88,
      margin: const EdgeInsets.only(left: 16, right: 24, top: 24, bottom: 120),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: AppColors.surfaceBright),
      ),
      child: Column(
        children: [
          const SizedBox(height: 24),
          for (int i = 0; i < items.length; i++)
            _RailButton(
              item: items[i],
              selected: i == selectedIndex,
              onTap: () => onChanged(i),
            ),
        ],
      ),
    );
  }
}

class FuturisticSideRailItem {
  const FuturisticSideRailItem(this.icon, this.label);
  final IconData icon;
  final String label;
}

class _RailButton extends StatelessWidget {
  const _RailButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final FuturisticSideRailItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 72,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          color: selected ? AppColors.surfaceBright : Colors.transparent,
        ),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? AppColors.accentDark : AppColors.surfaceBright,
              ),
              child: Icon(
                item.icon,
                color: selected ? Colors.white : AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              item.label,
              style: TextStyle(
                color: selected ? Colors.white : AppColors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
