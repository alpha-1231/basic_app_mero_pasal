import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/sync_status_screen.dart';
import 'screens/bookmarks_screen.dart';
import 'screens/my_business_entry_screen.dart';
import 'screens/business_login_screen.dart';
// import 'screens/business_dashboard_screen.dart';
// import 'screens/edit_business_screen.dart';
import 'providers/bookmark_provider.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: AppColors.bgBlue,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));
  runApp(const DukhesoApp());
}

class DukhesoApp extends StatelessWidget {
  const DukhesoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
            create: (_) => BookmarkProvider()..loadBookmarks())
      ],
      child: MaterialApp(
        title: 'Dukheso',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.light,
          scaffoldBackgroundColor: AppColors.bgBlue,
          colorScheme: const ColorScheme.light(
            primary: AppColors.primary,
            secondary: AppColors.primaryLight,
            surface: AppColors.cream,
            onPrimary: Colors.white,
            onSurface: AppColors.textPrimary,
          ),
          appBarTheme: AppBarTheme(
            centerTitle: false,
            elevation: 0,
            backgroundColor: Colors.transparent,
            foregroundColor: AppColors.textPrimary,
            systemOverlayStyle: SystemUiOverlayStyle.dark,
            toolbarHeight: 56,
          ),
          cardTheme: CardThemeData(
            elevation: 0,
            color: AppColors.creamGlass,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                side:
                    const BorderSide(color: AppColors.creamBorder, width: 0.5)),
            margin: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: AppColors.creamGlass,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                borderSide: const BorderSide(color: AppColors.creamBorder)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                borderSide: const BorderSide(color: AppColors.creamBorder)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                borderSide:
                    const BorderSide(color: AppColors.primary, width: 2)),
            contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl, vertical: AppSpacing.md),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md)),
              textStyle: AppTextStyles.labelLarge,
            ),
          ),
          textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  textStyle: AppTextStyles.labelLarge)),
          bottomSheetTheme: const BottomSheetThemeData(
              backgroundColor: AppColors.cream,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                      top: Radius.circular(AppRadius.xl)))),
          dialogTheme: DialogThemeData(
              backgroundColor: AppColors.cream,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.lg))),
          textTheme: const TextTheme(
            displayLarge: AppTextStyles.displayLarge,
            headlineMedium: AppTextStyles.headlineMedium,
            titleLarge: AppTextStyles.titleLarge,
            bodyMedium: AppTextStyles.bodyMedium,
            bodySmall: AppTextStyles.bodySmall,
            labelLarge: AppTextStyles.labelLarge,
          ),
          dividerTheme: const DividerThemeData(
              color: AppColors.creamBorder, thickness: 1, space: 1),
          iconTheme: const IconThemeData(color: AppColors.primary, size: 22),
        ),
        themeMode: ThemeMode.light,
        home: const SplashScreen(),
        routes: {
          '/home': (context) => const HomeScreen(),
          '/sync-status': (context) => const SyncStatusScreen(),
          '/bookmarks': (context) => const BookmarksScreen(),
          '/my-business': (context) => const MyBusinessEntryScreen(),
          '/business-login': (context) => const BusinessLoginScreen(),
        },
      ),
    );
  }
}
