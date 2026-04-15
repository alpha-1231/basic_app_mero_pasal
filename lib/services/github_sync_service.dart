import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'database_service.dart';

/// Downloads the latest database from GitHub repository with proper error handling.
class GithubSyncService {
  final DatabaseService _dbService = DatabaseService.instance;

  // Configuration - UPDATE THESE WITH YOUR ACTUAL GITHUB DETAILS
  static const String githubOwner = 'alpha-1231';
  static const String githubRepo = 'contact_business';
  static const String githubBranch = 'main';
  static const String dbFilePath =
      'database_backup.db'; // Match admin app database name

  // GitHub API base URL for raw file access
  static const String _rawBaseUrl = 'https://raw.githubusercontent.com';

  /// Sync database from GitHub with error handling.
  Future<SyncResult> syncDatabase() async {
    try {
      // Check if GitHub credentials are configured
      if (githubOwner == 'YOUR_USERNAME' || githubRepo == 'YOUR_REPO_NAME') {
        return SyncResult(
          success: false,
          message:
              'GitHub not configured. Please update credentials in github_sync_service.dart',
          needsConfig: true,
        );
      }

      // Download database from GitHub
      final dbFile = await _downloadDatabase();

      if (dbFile == null) {
        return SyncResult(
          success: false,
          message: 'Failed to download database from GitHub',
        );
      }

      // Replace local database
      await _dbService.replaceDatabase(dbFile);

      // Update sync metadata
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now().toIso8601String();
      await prefs.setString('last_sync_time', now);
      await prefs.setInt('sync_count', (prefs.getInt('sync_count') ?? 0) + 1);

      // Get business count
      final count = await _dbService.getBusinessCount();

      return SyncResult(
        success: true,
        message: 'Database synced successfully! $count businesses loaded.',
        businessCount: count,
        lastSync: now,
      );
    } catch (e) {
      return SyncResult(
        success: false,
        message: 'Sync failed:no internet connection or error occurred}',
      );
    }
  }

  /// Download database from GitHub raw URL.
  Future<File?> _downloadDatabase() async {
    final url =
        '$_rawBaseUrl/$githubOwner/$githubRepo/$githubBranch/$dbFilePath';

    debugPrint('Downloading database from: $url');

    final response =
        await http.get(Uri.parse(url)).timeout(const Duration(seconds: 30));

    if (response.statusCode == 404) {
      debugPrint('Database not found on GitHub (404). URL: $url');
      debugPrint(
        'Please ensure:\n'
        '1. Repository exists and is public\n'
        '2. Database file "$dbFilePath" exists in the repository\n'
        '3. GitHub owner and repo name are correct',
      );
      return null;
    }

    if (response.statusCode != 200) {
      debugPrint('Failed to download database: ${response.statusCode}');
      return null;
    }

    // Verify response is not empty
    if (response.bodyBytes.isEmpty) {
      debugPrint('Downloaded file is empty');
      return null;
    }

    // Save to temporary file
    final tempDir = await getTemporaryDirectory();
    final tempFile = File('${tempDir.path}/temp_database.db');
    await tempFile.writeAsBytes(response.bodyBytes);

    // Verify file was created successfully
    if (!await tempFile.exists()) {
      debugPrint('Failed to save temporary database file');
      return null;
    }

    debugPrint(
      'Database downloaded successfully: ${tempFile.lengthSync()} bytes',
    );
    return tempFile;
  }

  /// Check if GitHub is configured.
  static bool get isConfigured {
    return githubOwner != 'YOUR_USERNAME' && githubRepo != 'YOUR_REPO_NAME';
  }

  /// Get last sync time.
  Future<String?> getLastSyncTime() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('last_sync_time');
  }

  /// Get sync count.
  Future<int> getSyncCount() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('sync_count') ?? 0;
  }
}

class SyncResult {
  final bool success;
  final String message;
  final String? lastSync;
  final int? businessCount;
  final bool needsConfig;

  SyncResult({
    required this.success,
    required this.message,
    this.lastSync,
    this.businessCount,
    this.needsConfig = false,
  });
}
