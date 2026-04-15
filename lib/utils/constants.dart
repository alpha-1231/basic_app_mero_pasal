class AppConstants {
  static const String appName = 'Dukheso';
  static const String appTagline = 'Find the one you need';
  static const String appVersion = '1.0.0';

  // Default district - app retains this, user can change
  static const String defaultDistrict =
      ''; // Leave empty to show all, set to e.g. 'Kathmandu' to default

  // GitHub Configuration
  static const String githubOwner = 'YOUR_USERNAME';
  static const String githubRepo = 'YOUR_REPO_NAME';
  static const String githubBranch = 'main';
  static const String dbFilePath = 'database_backup.db';

  // Shared Preferences Keys
  static const String prefKeyLastSyncTime = 'last_sync_time';
  static const String prefKeySyncCount = 'sync_count';
  static const String prefKeyDefaultDistrict = 'default_district';

  // Routes
  static const String routeHome = '/';
  static const String routeBookmarks = '/bookmarks';
  static const String routeSyncStatus = '/sync-status';
}
