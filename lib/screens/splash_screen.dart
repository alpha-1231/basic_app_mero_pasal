import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../services/github_sync_service.dart';
import 'home_screen.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;
  String _statusMessage = 'Loading...';

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
        duration: const Duration(milliseconds: 800), vsync: this);
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeIn));
    _fadeCtrl.forward();
    _init();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    await Future.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;
    setState(() => _statusMessage = 'Syncing data...');
    await Future.any([
      GithubSyncService().syncDatabase(),
      Future.delayed(const Duration(seconds: 3))
    ]);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      pageBuilder: (c, a, s) => const HomeScreen(),
      transitionsBuilder: (c, a, s, child) =>
          FadeTransition(opacity: a, child: child),
      transitionDuration: const Duration(milliseconds: 300),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
            gradient: LinearGradient(
                colors: [AppColors.bgBlue, AppColors.bgBlueDark],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter)),
        child: SafeArea(
          child: Center(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Lottie Animation centered
                    SizedBox(
                      width: 160,
                      height: 160,
                      child: Lottie.asset('lib/animations/Running Cat.json',
                          repeat: true, fit: BoxFit.contain),
                    ),
                    const SizedBox(height: AppSpacing.xxl),

                    // App Name
                    Text(AppConstants.appName,
                        style: AppTextStyles.displayLarge),
                    const SizedBox(height: AppSpacing.sm),
                    Text(AppConstants.appTagline,
                        style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            letterSpacing: 0.5)),

                    const Spacer(),

                    // Status
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
                      child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        AppColors.primary))),
                            const SizedBox(width: AppSpacing.sm),
                            Text(_statusMessage,
                                style: AppTextStyles.bodySmall),
                          ]),
                    ),
                  ]),
            ),
          ),
        ),
      ),
    );
  }
}
