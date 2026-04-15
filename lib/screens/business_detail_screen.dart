import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/business.dart';
import '../providers/bookmark_provider.dart';
import '../utils/helpers.dart';
import '../theme/app_theme.dart';

class BusinessDetailScreen extends StatelessWidget {
  final Business business;
  const BusinessDetailScreen({super.key, required this.business});

  @override
  Widget build(BuildContext context) {
    final bm = context.watch<BookmarkProvider>();
    final isBm = bm.isBookmarked(business.id);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
            gradient: LinearGradient(
                colors: [AppColors.bgBlue, Color(0xFFF0F4FA)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter)),
        child: SafeArea(
          child: Column(children: [
            // Top Bar - Light Orange with back + save buttons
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
                Expanded(
                    child: Text(business.name,
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis)),
                IconButton(
                    icon: Icon(
                        isBm
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        size: 22,
                        color:
                            isBm ? AppColors.bookmark : AppColors.textPrimary),
                    onPressed: () => bm.toggleBookmark(business)),
              ]),
            ),

            // Content
            Expanded(
                child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                _HeaderCard(business: business),
                const SizedBox(height: AppSpacing.lg),
                if (business.phone != null ||
                    business.email != null ||
                    business.website != null) ...[
                  _ContactCard(business: business),
                  const SizedBox(height: AppSpacing.lg),
                ],
                if (business.formattedAddress.isNotEmpty) ...[
                  _LocationCard(business: business),
                  const SizedBox(height: AppSpacing.lg),
                ],
                if (business.description?.isNotEmpty ?? false) ...[
                  _Card(
                      title: 'Description',
                      child: Text(business.description!,
                          style: AppTextStyles.bodyMedium)),
                  const SizedBox(height: AppSpacing.lg),
                ],
                if (business.tagList.isNotEmpty) ...[
                  _Card(
                      title: 'Tags',
                      child: Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: business.tagList
                              .map((t) => Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.md,
                                      vertical: AppSpacing.xs),
                                  decoration: BoxDecoration(
                                      color: AppColors.orangeBar
                                          .withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(
                                          AppRadius.circular)),
                                  child: Text(t,
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.orangeAccent,
                                          fontWeight: FontWeight.w600))))
                              .toList())),
                ],
              ],
            )),
          ]),
        ),
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  final Business business;
  const _HeaderCard({required this.business});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
          color: AppColors.creamGlass,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.creamBorder),
          boxShadow: [AppShadows.card]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                  color: business.isActive
                      ? AppColors.success
                      : AppColors.inactive,
                  shape: BoxShape.circle)),
          const SizedBox(width: AppSpacing.sm),
          Text(business.isActive ? 'Active' : 'Inactive',
              style: TextStyle(
                  fontSize: 12,
                  color: business.isActive
                      ? AppColors.success
                      : AppColors.inactive,
                  fontWeight: FontWeight.w600)),
        ]),
        const SizedBox(height: AppSpacing.sm),
        Text(business.name, style: AppTextStyles.headlineMedium),
        if (business.category != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(business.category!, style: AppTextStyles.bodySmall),
        ],
      ]),
    );
  }
}

class _ContactCard extends StatelessWidget {
  final Business business;
  const _ContactCard({required this.business});
  @override
  Widget build(BuildContext context) {
    return _Card(
        title: 'Contact',
        child: Column(children: [
          if (business.phone != null)
            _CTile(
                icon: Icons.phone_rounded,
                label: 'Call',
                value: business.phone!,
                onTap: () => _phone(context, business.phone!)),
          if (business.altPhone != null)
            _CTile(
                icon: Icons.phone_android_rounded,
                label: 'Alt Call',
                value: business.altPhone!,
                onTap: () => _phone(context, business.altPhone!)),
          if (business.email != null &&
              ValidationHelper.isValidEmail(business.email))
            _CTile(
                icon: Icons.email_rounded,
                label: 'Email',
                value: business.email!,
                onTap: () => _email(context, business.email!)),
          if (business.website != null &&
              ValidationHelper.isValidUrl(business.website))
            _CTile(
                icon: Icons.language_rounded,
                label: 'Website',
                value: business.website!,
                onTap: () => _web(context, business.website!)),
        ]));
  }

  Future<void> _phone(BuildContext c, String p) async {
    final messenger = ScaffoldMessenger.maybeOf(c);
    final u = Uri(scheme: 'tel', path: p);
    if (await canLaunchUrl(u)) {
      await launchUrl(u, mode: LaunchMode.platformDefault);
    } else {
      _fb(messenger, 'Phone', p);
    }
  }

  Future<void> _email(BuildContext c, String e) async {
    final messenger = ScaffoldMessenger.maybeOf(c);
    final u = Uri(scheme: 'mailto', path: e);
    if (await canLaunchUrl(u)) {
      await launchUrl(u, mode: LaunchMode.platformDefault);
    } else {
      _fb(messenger, 'Email', e);
    }
  }

  Future<void> _web(BuildContext c, String u) async {
    final messenger = ScaffoldMessenger.maybeOf(c);
    final uri = Uri.parse(u.startsWith('http') ? u : 'https://$u');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      _fb(messenger, 'Website', u);
    }
  }

  void _fb(ScaffoldMessengerState? messenger, String l, String v) {
    Clipboard.setData(ClipboardData(text: v));
    messenger?.showSnackBar(SnackBar(
        content: Text('$l: $v'),
        action: SnackBarAction(label: 'OK', onPressed: () {}),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating));
  }
}

class _CTile extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final VoidCallback onTap;
  const _CTile(
      {required this.icon,
      required this.label,
      required this.value,
      required this.onTap});
  @override
  Widget build(BuildContext context) {
    return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Row(children: [
              Icon(icon, color: AppColors.orangeAccent, size: 20),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(label, style: AppTextStyles.bodySmall),
                    Text(value, style: AppTextStyles.bodyMedium)
                  ])),
              const Icon(Icons.arrow_forward_ios_rounded,
                  color: AppColors.orangeAccent, size: 14),
            ])));
  }
}

class _LocationCard extends StatelessWidget {
  final Business business;
  const _LocationCard({required this.business});
  @override
  Widget build(BuildContext context) {
    return _Card(
        title: 'Location',
        child: Column(children: [
          if (business.province != null)
            _Row(label: 'Province', value: business.province!),
          if (business.district != null)
            _Row(label: 'District', value: business.district!),
          if (business.municipality != null)
            _Row(label: 'Municipality', value: business.municipality!),
          if (business.ward != null)
            _Row(label: 'Ward', value: business.ward.toString()),
          if (business.tole != null) _Row(label: 'Tole', value: business.tole!),
          if (business.fullAddress != null)
            _Row(label: 'Full Address', value: business.fullAddress!),
        ]));
  }
}

class _Card extends StatelessWidget {
  final String title;
  final Widget child;
  const _Card({required this.title, required this.child});
  @override
  Widget build(BuildContext context) {
    return Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
            color: AppColors.creamGlass,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.creamBorder),
            boxShadow: [AppShadows.card]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: AppTextStyles.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          child,
        ]));
  }
}

class _Row extends StatelessWidget {
  final String label, value;
  const _Row({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
              width: 80, child: Text(label, style: AppTextStyles.bodySmall)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(value, style: AppTextStyles.bodyMedium)),
        ]));
  }
}
