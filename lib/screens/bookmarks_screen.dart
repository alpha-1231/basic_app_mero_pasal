import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/bookmark_provider.dart';
import '../widgets/business_card.dart';
import '../theme/app_theme.dart';

class BookmarksScreen extends StatelessWidget {
  const BookmarksScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final bm = context.watch<BookmarkProvider>();
    final list = bm.bookmarks;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
            gradient:
                LinearGradient(colors: [AppColors.bgBlue, Color(0xFFF0F4FA)])),
        child: SafeArea(
            child: Column(children: [
          Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md, vertical: AppSpacing.sm),
              decoration: const BoxDecoration(
                  gradient: LinearGradient(
                      colors: [AppColors.orangeBarLight, AppColors.orangeBar])),
              child: Row(children: [
                IconButton(
                    icon:
                        const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                    onPressed: () => Navigator.pop(context)),
                const SizedBox(width: AppSpacing.sm),
                Text('Bookmarks (${bm.bookmarkCount})',
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary)),
              ])),
          Expanded(
              child: list.isEmpty
                  ? Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                              color: AppColors.cream,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.circular)),
                          child: const Icon(Icons.bookmark_border_rounded,
                              size: 32, color: AppColors.textTertiary)),
                      const SizedBox(height: AppSpacing.lg),
                      Text('No bookmarks', style: AppTextStyles.headlineMedium),
                      const SizedBox(height: AppSpacing.sm),
                      Text('Tap the bookmark icon to save',
                          style: AppTextStyles.bodySmall),
                    ]))
                  : ListView.builder(
                      itemCount: list.length,
                      padding:
                          const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                      itemBuilder: (c, i) {
                        final b = list[i];
                        return Dismissible(
                            key: Key(b.id),
                            direction: DismissDirection.endToStart,
                            onDismissed: (_) => bm.removeBookmark(b.id),
                            background: Container(
                                margin: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.lg,
                                    vertical: AppSpacing.xs),
                                decoration: BoxDecoration(
                                    color: AppColors.error,
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.lg)),
                                alignment: Alignment.centerRight,
                                padding:
                                    const EdgeInsets.only(right: AppSpacing.xl),
                                child: const Icon(Icons.delete_rounded,
                                    color: Colors.white)),
                            child:
                                BusinessCard(business: b, showBookmark: true));
                      })),
        ])),
      ),
    );
  }
}
