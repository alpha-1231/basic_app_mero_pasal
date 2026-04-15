// import 'dart:io';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/database_service.dart';
import '../services/github_sync_service.dart';
import '../models/business.dart';
import '../widgets/business_card.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/filter_chips.dart';
// import '../screens/sync_status_screen.dart';
// import '../screens/bookmarks_screen.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _db = DatabaseService.instance;
  final _sync = GithubSyncService();
  final _searchCtrl = TextEditingController();

  List<Business> _all = [];
  List<Business> _filtered = [];
  List<String> _categories = [],
      _subCats = [],
      _provinces = [],
      _districts = [],
      _munis = [];

  String? _cat, _subCat, _prov, _dist, _muni;
  bool _loading = true, _syncing = false, _hasSearched = false;

  @override
  void initState() {
    super.initState();
    _load();
    _searchCtrl.addListener(_filter);
  }

  @override
  void dispose() {
    _searchCtrl.removeListener(_filter);
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _all = await _db.getAllBusinesses();
      _categories = await _db.getDistinctCategories();
      _provinces = await _db.getDistinctProvinces();
      _categories.sort();
      _provinces.sort();

      // Load default district from prefs
      final prefs = await SharedPreferences.getInstance();
      final savedDist = prefs.getString(AppConstants.prefKeyDefaultDistrict);
      if (savedDist != null && savedDist.isNotEmpty) {
        _dist = savedDist;
        _districts = await _db.getDistrictsByProvince(_dist!);
      }
    } catch (e) {
      if (mounted) {
        UIHelper.showSnackBar(context, 'Error loading data', isError: true);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<List<String>> _loadSubCats(String cat) async {
    final db = await _db.database;
    final rows = await db.query('businesses',
        columns: ['sub_category'],
        where:
            'sub_category IS NOT NULL AND sub_category != "" AND category = ?',
        whereArgs: [cat],
        groupBy: 'sub_category',
        orderBy: 'sub_category ASC');
    return rows.map((r) => r['sub_category'] as String).toList();
  }

  Future<List<String>> _loadDistricts(String prov) async =>
      _db.getDistrictsByProvince(prov);

  Future<List<String>> _loadMunis(String dist) async {
    final db = await _db.database;
    final rows = await db.query('businesses',
        columns: ['municipality'],
        where:
            'municipality IS NOT NULL AND municipality != "" AND district = ?',
        whereArgs: [dist],
        groupBy: 'municipality',
        orderBy: 'municipality ASC');
    return rows.map((r) => r['municipality'] as String).toList();
  }

  Future<void> _saveDefaultDistrict(String? d) async {
    final prefs = await SharedPreferences.getInstance();
    if (d != null && d.isNotEmpty) {
      await prefs.setString(AppConstants.prefKeyDefaultDistrict, d);
    } else {
      await prefs.remove(AppConstants.prefKeyDefaultDistrict);
    }
  }

  void _filter() {
    final q = _searchCtrl.text.toLowerCase().trim();
    final hasF = _cat != null ||
        _subCat != null ||
        _prov != null ||
        _dist != null ||
        _muni != null;
    setState(() {
      _hasSearched = q.isNotEmpty || hasF;
      _filtered = _all.where((b) {
        final mq = q.isEmpty ||
            b.name.toLowerCase().contains(q) ||
            (b.phone?.contains(q) ?? false) ||
            (b.email?.toLowerCase().contains(q) ?? false) ||
            (b.tags?.toLowerCase().contains(q) ?? false);
        return mq &&
            (_cat == null || b.category == _cat) &&
            (_subCat == null || b.subCategory == _subCat) &&
            (_prov == null || b.province == _prov) &&
            (_dist == null || b.district == _dist) &&
            (_muni == null || b.municipality == _muni);
      }).toList();
    });
  }

  Future<void> _doSync() async {
    final conn = await Connectivity().checkConnectivity();
    // ignore: unrelated_type_equality_checks
    if (conn == ConnectivityResult.none) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: const Text('No internet. Try again later.'),
            backgroundColor: AppColors.warning,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 1)));
      }
      return;
    }
    setState(() => _syncing = true);
    try {
      final r = await _sync.syncDatabase();
      if (r.success) await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Row(children: [
              Icon(r.success ? Icons.check_circle : Icons.warning,
                  color: Colors.white),
              const SizedBox(width: 12),
              Expanded(child: Text(r.message))
            ]),
            backgroundColor: r.success ? AppColors.success : AppColors.warning,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 1)));
      }
    } catch (e) {
      if (mounted) UIHelper.showSnackBar(context, 'Sync failed', isError: true);
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  void _clearAll() {
    _searchCtrl.clear();
    setState(() {
      _cat = null;
      _subCat = null;
      _subCats = [];
      _prov = null;
      _dist = null;
      _districts = [];
      _muni = null;
      _munis = [];
      _hasSearched = false;
    });
    _saveDefaultDistrict(null);
  }

  bool get _hasFilters =>
      _cat != null ||
      _subCat != null ||
      _prov != null ||
      _dist != null ||
      _muni != null;

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;

    return Scaffold(
      // 👇 Wrap body in GestureDetector to dismiss keyboard on tap outside
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.opaque,
        child: Container(
          decoration: const BoxDecoration(
              gradient: LinearGradient(
                  colors: [AppColors.bgBlue, Color(0xFFF0F4FA)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter)),
          child: Column(children: [
            // ─── COMPACT HEADER (Extends behind status bar, curved bottom) ───
            Container(
              padding: EdgeInsets.only(
                top: topPad + AppSpacing.sm,
                left: AppSpacing.md,
                right: AppSpacing.md,
                bottom: AppSpacing.xs,
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                    colors: [AppColors.orangeBarLight, AppColors.orangeBar],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Column(children: [
                // Row: Greeting + Name + Buttons
                Row(children: [
                  Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(TimeGreeting.getGreeting(),
                            style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textPrimary
                                    .withValues(alpha: 0.6),
                                fontWeight: FontWeight.w500)),
                        Text(AppConstants.appName,
                            style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary)),
                      ]),
                  const Spacer(),
                  IconButton(
                      icon: const Icon(Icons.business_center_outlined,
                          size: 20, color: AppColors.textPrimary),
                      onPressed: () =>
                          Navigator.pushNamed(context, '/my-business')),
                  IconButton(
                      icon: const Icon(Icons.bookmark_border_rounded,
                          size: 20, color: AppColors.textPrimary),
                      onPressed: () =>
                          Navigator.pushNamed(context, '/bookmarks')),
                  IconButton(
                      icon: _syncing
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.cloud_download_rounded,
                              size: 20, color: AppColors.textPrimary),
                      onPressed: _syncing ? null : _doSync),
                ]),
                const SizedBox(height: AppSpacing.sm),
                // Search Bar
                SearchBarWidget(
                    controller: _searchCtrl,
                    hintText: 'Search businesses...',
                    onChanged: (_) => _filter()),
              ]),
            ),

            const SizedBox(height: AppSpacing.sm),

            // ─── SCROLLABLE CONTENT ──────────────────────────────────────────
            Expanded(
                child: SingleChildScrollView(
                    child: Column(children: [
              // Filters
              if (!_hasSearched || _hasFilters)
                _Filters(
                  cat: _cat,
                  subCat: _subCat,
                  prov: _prov,
                  dist: _dist,
                  muni: _muni,
                  cats: _categories,
                  subCats: _subCats,
                  provs: _provinces,
                  dists: _districts,
                  munis: _munis,
                  onCat: (v) async {
                    setState(() {
                      _cat = v;
                      _subCat = null;
                      _subCats = [];
                    });
                    if (v != null) _subCats = await _loadSubCats(v);
                    _filter();
                  },
                  onSub: (v) {
                    setState(() => _subCat = v);
                    _filter();
                  },
                  onProv: (v) async {
                    setState(() {
                      _prov = v;
                      _dist = null;
                      _muni = null;
                      _districts = [];
                      _munis = [];
                    });
                    if (v != null) _districts = await _loadDistricts(v);
                    _filter();
                  },
                  onDist: (v) async {
                    setState(() {
                      _dist = v;
                      _muni = null;
                      _munis = [];
                    });
                    _saveDefaultDistrict(v);
                    if (v != null) _munis = await _loadMunis(v);
                    _filter();
                  },
                  onMuni: (v) {
                    setState(() => _muni = v);
                    _filter();
                  },
                  onClear: _clearAll,
                  hasFilters: _hasFilters,
                ),

              // Count
              if (_hasSearched)
                Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
                    child: Text('${_filtered.length} of ${_all.length}',
                        style: AppTextStyles.bodySmall)),

              // List
              _loading
                  ? const SizedBox(
                      height: 200,
                      child: Center(child: CircularProgressIndicator()))
                  : _hasSearched
                      ? (_filtered.isEmpty
                          ? _Empty(onClear: _clearAll, onSync: _doSync)
                          : ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _filtered.length,
                              padding: const EdgeInsets.symmetric(
                                  vertical: AppSpacing.sm),
                              itemBuilder: (c, i) =>
                                  BusinessCard(business: _filtered[i])))
                      : _Default(count: _all.length),

              const SizedBox(height: AppSpacing.xxl),
            ]))),
          ]),
        ),
      ),
    );
  }
}

// ─── Filters ────────────────────────────────────────────────────────────────────
class _Filters extends StatelessWidget {
  final String? cat, subCat, prov, dist, muni;
  final List<String> cats, subCats, provs, dists, munis;
  final Function(String?) onCat, onSub, onProv, onDist, onMuni;
  final VoidCallback onClear;
  final bool hasFilters;
  const _Filters(
      {required this.cat,
      required this.subCat,
      required this.prov,
      required this.dist,
      required this.muni,
      required this.cats,
      required this.subCats,
      required this.provs,
      required this.dists,
      required this.munis,
      required this.onCat,
      required this.onSub,
      required this.onProv,
      required this.onDist,
      required this.onMuni,
      required this.onClear,
      required this.hasFilters});

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Column(children: [
          _FRow(
              label: 'Category',
              onClear: cat != null ? () => onCat(null) : null,
              child: _FBtn(
                  label: cat ?? 'All',
                  sel: cat != null,
                  onTap: cat == null
                      ? () async {
                          final r = await FilterSelectionSheet.show(
                              context: context,
                              options: cats,
                              title: 'Category');
                          onCat(r);
                        }
                      : null)),
          _AnimF(
              visible: cat != null && subCats.isNotEmpty,
              child: _FRow(
                  label: 'Sub',
                  onClear: subCat != null ? () => onSub(null) : null,
                  child: _FBtn(
                      label: subCat ?? 'All',
                      sel: subCat != null,
                      onTap: subCat == null
                          ? () async {
                              final r = await FilterSelectionSheet.show(
                                  context: context,
                                  options: subCats,
                                  title: 'Sub-category');
                              onSub(r);
                            }
                          : null))),
          _FRow(
              label: 'Province',
              onClear: prov != null ? () => onProv(null) : null,
              child: _FBtn(
                  label: prov ?? 'All',
                  sel: prov != null,
                  onTap: prov == null
                      ? () async {
                          final r = await FilterSelectionSheet.show(
                              context: context,
                              options: provs,
                              title: 'Province');
                          onProv(r);
                        }
                      : null)),
          _AnimF(
              visible: prov != null && dists.isNotEmpty,
              child: _FRow(
                  label: 'District',
                  onClear: dist != null ? () => onDist(null) : null,
                  child: _FBtn(
                      label: dist ?? 'All',
                      sel: dist != null,
                      onTap: dist == null
                          ? () async {
                              final r = await FilterSelectionSheet.show(
                                  context: context,
                                  options: dists,
                                  title: 'District');
                              onDist(r);
                            }
                          : null))),
          _AnimF(
              visible: dist != null && munis.isNotEmpty,
              child: _FRow(
                  label: 'Municipality',
                  onClear: muni != null ? () => onMuni(null) : null,
                  child: _FBtn(
                      label: muni ?? 'All',
                      sel: muni != null,
                      onTap: muni == null
                          ? () async {
                              final r = await FilterSelectionSheet.show(
                                  context: context,
                                  options: munis,
                                  title: 'Municipality');
                              onMuni(r);
                            }
                          : null))),
          if (hasFilters)
            Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: TextButton.icon(
                    onPressed: onClear,
                    icon: const Icon(Icons.clear_all, size: 16),
                    label: const Text('Clear'))),
          const SizedBox(height: AppSpacing.sm),
        ]));
  }
}

class _FRow extends StatelessWidget {
  final String label;
  final Widget child;
  final VoidCallback? onClear;
  const _FRow({required this.label, required this.child, this.onClear});
  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(children: [
          SizedBox(
              width: 70, child: Text(label, style: AppTextStyles.bodySmall)),
          Expanded(child: child),
          if (onClear != null)
            IconButton(
                icon: const Icon(Icons.close, size: 18),
                onPressed: onClear,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                padding: EdgeInsets.zero),
        ]));
  }
}

class _AnimF extends StatelessWidget {
  final bool visible;
  final Widget child;
  const _AnimF({required this.visible, required this.child});
  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: const Duration(milliseconds: 200),
        child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: visible ? null : 0,
            child: visible ? child : const SizedBox.shrink()));
  }
}

class _FBtn extends StatelessWidget {
  final String label;
  final bool sel;
  final VoidCallback? onTap;
  const _FBtn({required this.label, required this.sel, this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: onTap,
        child: Container(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            decoration: BoxDecoration(
                color: onTap == null
                    ? AppColors.cream
                    : (sel
                        ? AppColors.orangeBar.withValues(alpha: 0.15)
                        : AppColors.creamGlass),
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                    color: onTap == null
                        ? AppColors.creamBorder
                        : (sel ? AppColors.orangeBar : AppColors.creamBorder),
                    width: sel ? 1.5 : 1)),
            child: Row(children: [
              Icon(Icons.chevron_right_rounded,
                  size: 16,
                  color: onTap == null
                      ? AppColors.textTertiary
                      : (sel
                          ? AppColors.orangeAccent
                          : AppColors.textSecondary)),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                  child: Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 13,
                          color: onTap == null
                              ? AppColors.textTertiary
                              : (sel
                                  ? AppColors.orangeAccent
                                  : AppColors.textPrimary),
                          fontWeight:
                              sel ? FontWeight.w600 : FontWeight.normal))),
            ])));
  }
}

// ─── States ─────────────────────────────────────────────────────────────────────
class _Default extends StatelessWidget {
  final int count;
  const _Default({required this.count});
  @override
  Widget build(BuildContext context) {
    return Center(
        child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [
                        AppColors.orangeBarLight,
                        AppColors.orangeBar
                      ]),
                      borderRadius: BorderRadius.circular(AppRadius.circular)),
                  child: const Icon(Icons.search_rounded,
                      size: 36, color: Colors.white)),
              const SizedBox(height: AppSpacing.xl),
              Text('Find businesses near you',
                  style: AppTextStyles.headlineMedium),
              const SizedBox(height: AppSpacing.sm),
              Text('$count businesses available\nSearch or filter to explore',
                  textAlign: TextAlign.center, style: AppTextStyles.bodySmall),
            ])));
  }
}

class _Empty extends StatelessWidget {
  final VoidCallback onClear, onSync;
  const _Empty({required this.onClear, required this.onSync});
  @override
  Widget build(BuildContext context) {
    return Center(
        child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                      color: AppColors.cream,
                      borderRadius: BorderRadius.circular(AppRadius.circular)),
                  child: const Icon(Icons.search_off_rounded,
                      size: 32, color: AppColors.textTertiary)),
              const SizedBox(height: AppSpacing.lg),
              Text('No results', style: AppTextStyles.headlineMedium),
              const SizedBox(height: AppSpacing.sm),
              Text('Try different filters', style: AppTextStyles.bodySmall),
              const SizedBox(height: AppSpacing.xl),
              ElevatedButton.icon(
                  onPressed: onClear,
                  icon: const Icon(Icons.clear_all),
                  label: const Text('Clear')),
            ])));
  }
}
