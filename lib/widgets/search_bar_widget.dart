import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SearchBarWidget extends StatefulWidget {
  final TextEditingController? controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final FocusNode? focusNode;
  const SearchBarWidget(
      {super.key,
      this.controller,
      this.hintText = 'Search businesses...',
      this.onChanged,
      this.focusNode});

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  late TextEditingController _ctrl;
  bool _has = false;

  @override
  void initState() {
    super.initState();
    _ctrl = widget.controller ?? TextEditingController();
    _has = _ctrl.text.isNotEmpty;
    _ctrl.addListener(() => setState(() => _has = _ctrl.text.isNotEmpty));
  }

  @override
  void dispose() {
    if (widget.controller == null) _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
          color: AppColors.creamGlass,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.creamBorder),
          boxShadow: [AppShadows.card]),
      child: TextField(
        controller: _ctrl,
        focusNode: widget.focusNode,
        onChanged: widget.onChanged,
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: const TextStyle(color: AppColors.textTertiary),
          prefixIcon: const Icon(Icons.search_rounded,
              color: AppColors.textTertiary, size: 22),
          suffixIcon: _has
              ? IconButton(
                  icon: const Icon(Icons.cancel_rounded,
                      color: AppColors.textTertiary, size: 20),
                  onPressed: () {
                    _ctrl.clear();
                    widget.onChanged?.call('');
                  })
              : null,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              borderSide: BorderSide.none),
          filled: true,
          fillColor: Colors.transparent,
          contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg, vertical: AppSpacing.md),
        ),
        textInputAction: TextInputAction.search,
      ),
    );
  }
}
