import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/business.dart';
import '../screens/business_detail_screen.dart';
import '../providers/bookmark_provider.dart';
import '../theme/app_theme.dart';

class BusinessCard extends StatelessWidget {
  final Business business;
  final bool showBookmark;
  final VoidCallback? onTap;
  const BusinessCard(
      {super.key,
      required this.business,
      this.showBookmark = false,
      this.onTap});

  @override
  Widget build(BuildContext context) {
    final bm = context.watch<BookmarkProvider>();
    final isBm = bm.isBookmarked(business.id);
    return Card(
      child: InkWell(
        onTap: onTap ??
            () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => BusinessDetailScreen(business: business))),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                  width: 4,
                  height: 45,
                  decoration: BoxDecoration(
                      color: business.isActive
                          ? AppColors.success
                          : AppColors.inactive,
                      borderRadius: BorderRadius.circular(AppRadius.sm))),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(business.name,
                        style: AppTextStyles.titleLarge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    if (business.category != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(business.category!,
                          style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.orangeAccent,
                              fontWeight: FontWeight.w500)),
                    ],
                    if (business.formattedAddress.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Row(children: [
                        const Icon(Icons.location_on_outlined,
                            size: 13, color: AppColors.textTertiary),
                        const SizedBox(width: 4),
                        Expanded(
                            child: Text(business.formattedAddress,
                                style: AppTextStyles.bodySmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis)),
                      ]),
                    ],
                    if (business.phone != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Row(children: [
                        const Icon(Icons.phone_outlined,
                            size: 13, color: AppColors.textTertiary),
                        const SizedBox(width: 4),
                        Text(business.phone!, style: AppTextStyles.bodySmall),
                      ]),
                    ],
                    if (business.tagList.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.sm),
                      SizedBox(
                          height: 22,
                          child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: business.tagList.take(3).length,
                              itemBuilder: (c, i) => Container(
                                  margin: const EdgeInsets.only(
                                      right: AppSpacing.xs),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.sm, vertical: 2),
                                  decoration: BoxDecoration(
                                      color: AppColors.cream,
                                      borderRadius: BorderRadius.circular(
                                          AppRadius.circular),
                                      border: Border.all(
                                          color: AppColors.creamBorder)),
                                  child: Text(business.tagList[i],
                                      style: AppTextStyles.caption)))),
                    ],
                  ])),
              Column(children: [
                if (showBookmark || isBm)
                  IconButton(
                      icon: Icon(
                          isBm
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          color: isBm
                              ? AppColors.bookmark
                              : AppColors.textTertiary,
                          size: 20),
                      onPressed: () => bm.toggleBookmark(business),
                      constraints:
                          const BoxConstraints(minWidth: 28, minHeight: 28),
                      padding: EdgeInsets.zero),
                const Icon(Icons.chevron_right_rounded,
                    color: AppColors.textTertiary, size: 18),
              ]),
            ])),
      ),
    );
  }
}
