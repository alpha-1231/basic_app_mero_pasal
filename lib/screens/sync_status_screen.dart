import 'package:flutter/material.dart';
import '../services/github_sync_service.dart';
import '../theme/app_theme.dart';

class SyncStatusScreen extends StatefulWidget {
  const SyncStatusScreen({super.key});
  @override
  State<SyncStatusScreen> createState() => _SyncStatusScreenState();
}

class _SyncStatusScreenState extends State<SyncStatusScreen> {
  final _svc = GithubSyncService();
  String? _last;
  int _count = 0;
  bool _loading = true, _syncing = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    _last = await _svc.getLastSyncTime();
    _count = await _svc.getSyncCount();
    setState(() => _loading = false);
  }

  Future<void> _sync() async {
    setState(() => _syncing = true);
    final r = await _svc.syncDatabase();
    final ctx = context;
    setState(() => _syncing = false);
    if (!mounted) return;
    if (r.success) {
      await _load();
      if (ctx.mounted) _snack(ctx, r.message, true);
    } else {
      if (ctx.mounted) _snack(ctx, r.message, false);
    }
  }

  void _snack(BuildContext c, String m, bool ok) {
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(
        content: Row(children: [
          Icon(ok ? Icons.check_circle : Icons.warning, color: Colors.white),
          const SizedBox(width: 12),
          Expanded(child: Text(m))
        ]),
        backgroundColor: ok ? AppColors.success : AppColors.warning,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1)));
  }

  @override
  Widget build(BuildContext context) {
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
                Text('Sync Status',
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary)),
              ])),
          Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(AppSpacing.xxl),
                      child: Column(children: [
                        Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                                gradient: const LinearGradient(colors: [
                                  AppColors.orangeBarLight,
                                  AppColors.orangeBar
                                ]),
                                borderRadius:
                                    BorderRadius.circular(AppRadius.circular)),
                            child: const Icon(Icons.cloud_done_rounded,
                                size: 30, color: Colors.white)),
                        const SizedBox(height: AppSpacing.xxl),
                        const Text('Database Sync',
                            style: AppTextStyles.headlineMedium),
                        const SizedBox(height: AppSpacing.sm),
                        Text('Download latest business directory',
                            style: AppTextStyles.bodySmall),
                        const SizedBox(height: AppSpacing.xxl),
                        Row(children: [
                          Expanded(
                              child: _SC(
                                  icon: Icons.schedule_rounded,
                                  title: 'Last Sync',
                                  value:
                                      _last != null ? _fmt(_last!) : 'Never')),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                              child: _SC(
                                  icon: Icons.sync_rounded,
                                  title: 'Syncs',
                                  value: _count.toString())),
                        ]),
                        const SizedBox(height: AppSpacing.xxl),
                        SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                                onPressed: _syncing ? null : _sync,
                                icon: _syncing
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                    Colors.white)))
                                    : const Icon(Icons.sync_rounded),
                                label: Text(
                                    _syncing ? 'Syncing...' : 'Sync Now'))),
                        const SizedBox(height: AppSpacing.xxl),
                        Container(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            decoration: BoxDecoration(
                                color:
                                    AppColors.primary.withValues(alpha: 0.05),
                                borderRadius:
                                    BorderRadius.circular(AppRadius.lg),
                                border: Border.all(
                                    color: AppColors.primary
                                        .withValues(alpha: 0.15))),
                            child: Text(
                                '• Downloads latest from GitHub\n• Replaces local database\n• Works offline after sync',
                                style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                    height: 1.6))),
                      ]))),
        ])),
      ),
    );
  }

  String _fmt(String iso) {
    try {
      final d = DateTime.parse(iso);
      final diff = DateTime.now().difference(d);
      if (diff.inMinutes < 1) return 'Just now';
      if (diff.inHours < 1) return '${diff.inMinutes}m ago';
      if (diff.inDays < 1) return '${diff.inHours}h ago';
      return '${diff.inDays}d ago';
    } catch (_) {
      return 'Unknown';
    }
  }
}

class _SC extends StatelessWidget {
  final IconData icon;
  final String title, value;
  const _SC({required this.icon, required this.title, required this.value});
  @override
  Widget build(BuildContext context) {
    return Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
            color: AppColors.creamGlass,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.creamBorder),
            boxShadow: [AppShadows.card]),
        child: Column(children: [
          Icon(icon, color: AppColors.orangeAccent, size: 24),
          const SizedBox(height: AppSpacing.sm),
          Text(value, style: AppTextStyles.headlineMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(title, style: AppTextStyles.bodySmall),
        ]));
  }
}
