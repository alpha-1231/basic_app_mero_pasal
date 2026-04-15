import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class FilterChipData {
  final String label;
  final String? value;
  final IconData? icon;
  const FilterChipData({required this.label, this.value, this.icon});
}

class FilterChipsWidget extends StatelessWidget {
  final List<FilterChipData> chips;
  final int? selectedIndex;
  final ValueChanged<int> onChipSelected;
  const FilterChipsWidget(
      {super.key,
      required this.chips,
      this.selectedIndex,
      required this.onChipSelected});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
        height: 36,
        child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: chips.length,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            itemBuilder: (c, i) {
              final chip = chips[i];
              final sel = i == selectedIndex;
              return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: GestureDetector(
                      onTap: () => onChipSelected(i),
                      child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.sm),
                          decoration: BoxDecoration(
                              color: sel
                                  ? AppColors.orangeBar.withValues(alpha: 0.15)
                                  : AppColors.cream,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.circular),
                              border: Border.all(
                                  color: sel
                                      ? AppColors.orangeBar
                                      : AppColors.creamBorder,
                                  width: sel ? 1.5 : 1)),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            if (chip.icon != null) ...[
                              Icon(chip.icon,
                                  size: 14,
                                  color: sel
                                      ? AppColors.orangeAccent
                                      : AppColors.textSecondary),
                              const SizedBox(width: AppSpacing.xs)
                            ],
                            Text(chip.label,
                                style: TextStyle(
                                    fontSize: 12,
                                    color: sel
                                        ? AppColors.orangeAccent
                                        : AppColors.textSecondary,
                                    fontWeight: sel ? FontWeight.w600 : null)),
                          ]))));
            }));
  }
}

class FilterSelectionSheet {
  static Future<String?> show(
      {required BuildContext context,
      required List<String> options,
      required String title,
      String? currentValue}) async {
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(AppRadius.xl))),
      builder: (context) => SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: 36,
            height: 4,
            margin: const EdgeInsets.only(
                top: AppSpacing.md, bottom: AppSpacing.sm),
            decoration: BoxDecoration(
                color: AppColors.creamBorder,
                borderRadius: BorderRadius.circular(AppRadius.circular))),
        Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Text(title, style: AppTextStyles.headlineMedium)),
        const Divider(height: 1),
        Flexible(
            child: ListView.builder(
                shrinkWrap: true,
                itemCount: options.length,
                itemBuilder: (c, i) {
                  final opt = options[i];
                  final sel = opt == currentValue;
                  return ListTile(
                      title: Text(opt),
                      trailing: sel
                          ? const Icon(Icons.check_rounded,
                              color: AppColors.orangeAccent)
                          : null,
                      selected: sel,
                      onTap: () => Navigator.pop(context, opt));
                })),
        const SizedBox(height: AppSpacing.sm),
      ])),
    );
  }
}
