# 📱 BizRegistry User App - Complete Architecture Guide

## 🎯 App Purpose
A **business directory app with profile management** that:
1. Downloads the SQLite database from a GitHub repository for browsing businesses
2. Allows business owners to manage their own business profile via credential verification
3. Enables membership renewal with payment proof submission

---

## 📐 Architecture Overview

```
┌──────────────────────────────────────────────────────────────────┐
│                    USER APP (Flutter)                             │
├──────────────────────────────────────────────────────────────────┤
│                                                                   │
│  ┌─────────────────┐    ┌──────────────┐    ┌─────────────────┐ │
│  │   UI Layer      │    │  Data Layer  │    │  Services       │ │
│  │   (Screens)     │◄──►│  (Models +   │◄──►│  (Network +     │ │
│  │                 │    │   SQLite)    │    │   DB Sync +     │ │
│  │ • Browse        │    │              │    │   Auth +        │ │
│  │ • My Business   │    │              │    │   Management)   │ │
│  │ • Profile Mgmt  │    │              │    │                 │ │
│  │ • Renewal       │    │              │    │                 │ │
│  └─────────────────┘    └──────────────┘    └─────────────────┘ │
│                                                                   │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │              GitHub Raw Content API                       │   │
│  │  (Downloads database_backup_YYYYMMDD.db file)            │   │
│  └──────────────────────────────────────────────────────────┘   │
└──────────────────────────────────────────────────────────────────┘
```

---

## 🏗️ App Structure

```
user_app/
├── lib/
│   ├── main.dart                    # App entry point
│   ├── models/
│   │   ├── business.dart           # Business data model (with password)
│   │   └── payment.dart            # Payment data model
│   ├── services/
│   │   ├── database_service.dart   # SQLite database management
│   │   ├── github_sync_service.dart # Download DB from GitHub
│   │   ├── search_service.dart     # Search & filter logic
│   │   ├── business_auth_service.dart  # NEW: Credential verification
│   │   └── business_management_service.dart  # NEW: Profile updates
│   ├── screens/
│   │   ├── home_screen.dart        # Main screen with search
│   │   ├── business_detail_screen.dart # Business details view
│   │   ├── sync_status_screen.dart # Shows last sync time
│   │   ├── my_business_entry_screen.dart    # NEW: Entry point
│   │   ├── business_login_screen.dart       # NEW: ID + Password input
│   │   ├── business_dashboard_screen.dart   # NEW: Profile management
│   │   ├── edit_business_screen.dart        # NEW: Edit profile
│   │   ├── membership_screen.dart           # NEW: View/renew membership
│   │   └── renewal_payment_screen.dart      # NEW: Payment with proof
│   ├── widgets/
│   │   ├── business_card.dart      # Business list item widget
│   │   ├── search_bar_widget.dart  # Custom search bar
│   │   └── filter_chips.dart       # Category/location filter chips
│   └── utils/
│       ├── constants.dart          # App constants
│       └── helpers.dart            # Utility functions
├── pubspec.yaml
└── README.md
```

---

## 🔧 Dependencies (pubspec.yaml)

```yaml
name: biz_registry_user
description: Business directory app that syncs from GitHub database

dependencies:
  flutter:
    sdk: flutter
  
  # Database
  sqflite: ^2.3.0                # SQLite database
  path: ^1.9.0                   # File paths
  
  # Network
  http: ^1.1.0                   # HTTP requests for GitHub API
  dio: ^5.4.0                    # Alternative: better HTTP client
  
  # State Management
  provider: ^6.1.1               # Simple state management
  
  # Utilities
  path_provider: ^2.1.5          # App documents directory
  shared_preferences: ^2.2.2     # Store sync metadata
  intl: ^0.19.0                  # Date formatting
  cached_network_image: ^3.3.1   # If showing business logos

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
```

---

## 📦 Models

### Business Model (`lib/models/business.dart`)

```dart
class Business {
  final String id;
  final String name;
  final String? category;
  final String? subCategory;
  final String? province;
  final String? district;
  final String? municipality;
  final int? ward;
  final String? tole;
  final String? fullAddress;      // Computed: "Tole, Municipality, District, Province"
  final String? phone;
  final String? altPhone;
  final String? email;
  final String? website;
  final String? description;
  final String? tags;             // Comma-separated: "restaurant,veg,parking"
  final String? photoPath;        // Path to business photo
  final String? password;         // NEW: Password for user app access
  final int status;               // 0 = inactive, 1 = active
  final String? membershipAt;
  final String? expiryAt;

  bool get isActive => status == 1;

  Business({
    required this.id,
    required this.name,
    this.category,
    // ... other fields
    this.password,  // NEW
  });

  factory Business.fromMap(Map<String, dynamic> map) {
    return Business(
      id: map['id'] as String,
      name: map['name'] as String,
      category: map['category'] as String?,
      // ... map all fields
      password: map['password'] as String?,  // NEW
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      // ... all fields
      'password': password,  // NEW
    };
  }

  @override
  String toString() => 'Business(id: $id, name: $name)';
}
```

---

## 🗄️ Services

### 1. Database Service (`lib/services/database_service.dart`)

```dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../models/business.dart';

/// Manages the local SQLite database copied from GitHub
class DatabaseService {
  static const _dbName = 'business_directory.db';
  static Database? _database;

  /// Opens the local database
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final dbPath = join(docsDir.path, _dbName);
    
    return openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, version) {
        // Create tables (used when importing fresh database)
      },
    );
  }

  /// Replace database with a new file (called during sync)
  Future<void> replaceDatabase(File newDbFile) async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
    
    final docsDir = await getApplicationDocumentsDirectory();
    final dbPath = join(docsDir.path, _dbName);
    
    // Copy new database
    await newDbFile.copy(dbPath);
  }

  /// Search businesses by query string
  Future<List<Business>> searchBusinesses({
    String? query,
    String? category,
    String? province,
    String? district,
    String? status,
    String? tags,
  }) async {
    final db = await database;
    
    final whereClauses = <String>[];
    final whereArgs = <dynamic>[];
    
    // Name/Phone/Email/Tags search
    if (query != null && query.isNotEmpty) {
      final q = '%$query%';
      whereClauses.add(
        '(name LIKE ? OR phone LIKE ? OR email LIKE ? OR tags LIKE ?)'
      );
      whereArgs.addAll([q, q, q, q]);
    }
    
    // Category filter
    if (category != null) {
      whereClauses.add('category = ?');
      whereArgs.add(category);
    }
    
    // Province filter
    if (province != null) {
      whereClauses.add('province = ?');
      whereArgs.add(province);
    }
    
    // District filter
    if (district != null) {
      whereClauses.add('district = ?');
      whereArgs.add(district);
    }
    
    // Status filter
    if (status == 'active') {
      whereClauses.add('status = 1');
    } else if (status == 'inactive') {
      whereClauses.add('status = 0');
    }
    
    final where = whereClauses.isEmpty ? null : whereClauses.join(' AND ');
    
    final rows = await db.query(
      'businesses',
      where: where,
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'name ASC',
    );
    
    return rows.map(Business.fromMap).toList();
  }

  /// Get all businesses
  Future<List<Business>> getAllBusinesses() async {
    final db = await database;
    final rows = await db.query('businesses', orderBy: 'name ASC');
    return rows.map(Business.fromMap).toList();
  }

  /// Get business by ID
  Future<Business?> getBusinessById(String id) async {
    final db = await database;
    final rows = await db.query(
      'businesses',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : Business.fromMap(rows.first);
  }

  /// Get distinct categories for filter dropdown
  Future<List<String>> getDistinctCategories() async {
    final db = await database;
    final rows = await db.query(
      'businesses',
      columns: ['category'],
      where: 'category IS NOT NULL',
      groupBy: 'category',
      orderBy: 'category ASC',
    );
    return rows.map((r) => r['category'] as String).toList();
  }

  /// Get distinct provinces
  Future<List<String>> getDistinctProvinces() async {
    final db = await database;
    final rows = await db.query(
      'businesses',
      columns: ['province'],
      where: 'province IS NOT NULL',
      groupBy: 'province',
      orderBy: 'province ASC',
    );
    return rows.map((r) => r['province'] as String).toList();
  }

  /// Get total count of businesses
  Future<int> getBusinessCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM businesses');
    return result.first['count'] as int? ?? 0;
  }
}
```

### 2. GitHub Sync Service (`lib/services/github_sync_service.dart`)

```dart
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'database_service.dart';

/// Downloads the latest database from GitHub repository
class GithubSyncService {
  final DatabaseService _dbService = DatabaseService();
  
  // Configuration - CHANGE THESE VALUES
  static const String githubOwner = 'YOUR_USERNAME';
  static const String githubRepo = 'YOUR_REPO_NAME';
  static const String githubBranch = 'main';
  static const String dbFilePath = 'database_backup.db';  // Path in repo
  
  // GitHub API base URL for raw file access
  static const String _rawBaseUrl = 
      'https://raw.githubusercontent.com';

  /// Sync database from GitHub
  Future<SyncResult> syncDatabase() async {
    try {
      // 1. Check last sync time
      final prefs = await SharedPreferences.getInstance();
      final lastSync = prefs.getString('last_sync_time');
      
      // 2. Download database from GitHub
      final dbFile = await _downloadDatabase();
      
      if (dbFile == null) {
        return SyncResult(
          success: false,
          message: 'Failed to download database from GitHub',
        );
      }
      
      // 3. Replace local database
      await _dbService.replaceDatabase(dbFile);
      
      // 4. Update sync metadata
      final now = DateTime.now().toIso8601String();
      await prefs.setString('last_sync_time', now);
      await prefs.setInt('sync_count', (prefs.getInt('sync_count') ?? 0) + 1);
      
      return SyncResult(
        success: true,
        message: 'Database synced successfully',
        lastSync: now,
      );
    } catch (e) {
      return SyncResult(
        success: false,
        message: 'Sync failed: $e',
      );
    }
  }

  /// Download database from GitHub raw URL
  Future<File?> _downloadDatabase() async {
    final url = '$_rawBaseUrl/$githubOwner/$githubRepo/$githubBranch/$dbFilePath';
    
    final response = await http.get(Uri.parse(url));
    
    if (response.statusCode != 200) {
      print('Failed to download database: ${response.statusCode}');
      return null;
    }
    
    // Save to temporary file
    final tempDir = await getTemporaryDirectory();
    final tempFile = File('${tempDir.path}/temp_database.db');
    await tempFile.writeAsBytes(response.bodyBytes);
    
    return tempFile;
  }

  /// Get last sync time
  Future<String?> getLastSyncTime() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('last_sync_time');
  }

  /// Get sync count
  Future<int> getSyncCount() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('sync_count') ?? 0;
  }
}

class SyncResult {
  final bool success;
  final String message;
  final String? lastSync;
  
  SyncResult({
    required this.success,
    required this.message,
    this.lastSync,
  });
}
```

### 3. Search Service (`lib/services/search_service.dart`)

```dart
import '../models/business.dart';
import 'database_service.dart';

/// Handles search and filter logic
class SearchService {
  final DatabaseService _dbService = DatabaseService();

  /// Search businesses with multiple filters
  Future<List<Business>> search({
    String? query,
    String? category,
    String? subCategory,
    String? province,
    String? district,
    String? municipality,
    String? status,
    String? tags,
  }) async {
    return _dbService.searchBusinesses(
      query: query,
      category: category,
      province: province,
      district: district,
    );
  }

  /// Search by tags (comma-separated)
  Future<List<Business>> searchByTags(List<String> tags) async {
    final db = await _dbService.database;
    
    final results = <Business>[];
    
    for (final tag in tags) {
      final rows = await db.query(
        'businesses',
        where: 'tags LIKE ?',
        whereArgs: ['%$tag%'],
      );
      results.addAll(rows.map(Business.fromMap));
    }
    
    // Remove duplicates
    final uniqueIds = <String>{};
    return results.where((b) {
      if (uniqueIds.contains(b.id)) return false;
      uniqueIds.add(b.id);
      return true;
    }).toList();
  }
}
```

---

## 🖥️ Screens

### 1. Home Screen (`lib/screens/home_screen.dart`)

```dart
import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../services/github_sync_service.dart';
import '../models/business.dart';
import '../widgets/business_card.dart';

/// Main screen with search bar, filters, and business list
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _dbService = DatabaseService();
  final _syncService = GithubSyncService();
  final _searchController = TextEditingController();
  
  List<Business> _businesses = [];
  List<Business> _filtered = [];
  List<String> _categories = [];
  List<String> _provinces = [];
  
  String? _selectedCategory;
  String? _selectedProvince;
  bool _loading = true;
  bool _syncing = false;
  
  @override
  void initState() {
    super.initState();
    _loadData();
    _searchController.addListener(_applyFilters);
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    
    // Load businesses
    _businesses = await _dbService.getAllBusinesses();
    
    // Load filter options
    _categories = await _dbService.getDistinctCategories();
    _provinces = await _dbService.getDistinctProvinces();
    
    _applyFilters();
    setState(() => _loading = false);
  }

  void _applyFilters() {
    final query = _searchController.text.toLowerCase();
    
    setState(() {
      _filtered = _businesses.where((b) {
        // Search query
        final matchesQuery = query.isEmpty ||
            b.name.toLowerCase().contains(query) ||
            (b.phone?.contains(query) ?? false) ||
            (b.tags?.toLowerCase().contains(query) ?? false);
        
        // Category filter
        final matchesCategory = _selectedCategory == null ||
            b.category == _selectedCategory;
        
        // Province filter
        final matchesProvince = _selectedProvince == null ||
            b.province == _selectedProvince;
        
        return matchesQuery && matchesCategory && matchesProvince;
      }).toList();
    });
  }

  Future<void> _syncDatabase() async {
    setState(() => _syncing = true);
    
    final result = await _syncService.syncDatabase();
    
    if (result.success) {
      await _loadData();
    }
    
    setState(() => _syncing = false);
    
    // Show result
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: result.success ? Colors.green : Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Business Directory'),
        actions: [
          IconButton(
            icon: _syncing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.sync),
            onPressed: _syncing ? null : _syncDatabase,
            tooltip: 'Sync Database',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by name, phone, tags...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          
          // Filter chips
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip(
                    label: _selectedCategory ?? 'All Categories',
                    selected: _selectedCategory != null,
                    onTap: () => _showCategoryPicker(),
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    label: _selectedProvince ?? 'All Provinces',
                    selected: _selectedProvince != null,
                    onTap: () => _showProvincePicker(),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 8),
          
          // Results count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text('${_filtered.length} businesses found'),
          ),
          
          const SizedBox(height: 8),
          
          // Business list
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _filtered.isEmpty
                    ? const Center(child: Text('No businesses found'))
                    : ListView.builder(
                        itemCount: _filtered.length,
                        itemBuilder: (context, index) {
                          final business = _filtered[index];
                          return BusinessCard(business: business);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? Colors.blue.withValues(alpha:0.1) : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? Colors.blue : Colors.grey.shade400,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.blue : Colors.black87,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  void _showCategoryPicker() {
    showModalBottomSheet(
      context: context,
      builder: (context) => ListView.builder(
        itemCount: _categories.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return ListTile(
              title: const Text('All Categories'),
              onTap: () {
                setState(() => _selectedCategory = null);
                Navigator.pop(context);
              },
            );
          }
          final category = _categories[index - 1];
          return ListTile(
            title: Text(category),
            onTap: () {
              setState(() => _selectedCategory = category);
              Navigator.pop(context);
            },
          );
        },
      ),
    );
  }

  void _showProvincePicker() {
    // Similar to category picker
  }
}
```

### 2. Business Detail Screen (`lib/screens/business_detail_screen.dart`)

```dart
import 'package:flutter/material.dart';
import '../models/business.dart';
import 'package:url_launcher/url_launcher.dart';

/// Shows full details of a single business
class BusinessDetailScreen extends StatelessWidget {
  final Business business;
  
  const BusinessDetailScreen({super.key, required this.business});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(business.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Status badge
          Row(
            children: [
              Icon(
                business.isActive ? Icons.check_circle : Icons.cancel,
                color: business.isActive ? Colors.green : Colors.red,
              ),
              const SizedBox(width: 8),
              Text(
                business.isActive ? 'Active' : 'Inactive',
                style: TextStyle(
                  color: business.isActive ? Colors.green : Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          
          const Divider(),
          
          // Basic info
          _buildInfoTile(Icons.business, 'Category', business.category),
          _buildInfoTile(Icons.subtitles, 'Sub-Category', business.subCategory),
          
          const Divider(),
          
          // Location
          _buildInfoTile(Icons.location_on, 'Province', business.province),
          _buildInfoTile(Icons.map, 'District', business.district),
          _buildInfoTile(Icons.location_city, 'Municipality', business.municipality),
          _buildInfoTile(Icons.home, 'Tole', business.tole),
          _buildInfoTile(Icons.pin_drop, 'Full Address', business.fullAddress),
          
          const Divider(),
          
          // Contact
          _buildInfoTile(Icons.phone, 'Phone', business.phone),
          _buildInfoTile(Icons.phone_android, 'Alt Phone', business.altPhone),
          _buildInfoTile(Icons.email, 'Email', business.email),
          _buildInfoTile(Icons.web, 'Website', business.website),
          
          const Divider(),
          
          // Tags
          if (business.tags != null) ...[
            const Text('Tags', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: business.tags!.split(',').map((tag) {
                return Chip(
                  label: Text(tag.trim()),
                  backgroundColor: Colors.blue.withValues(alpha:0.1),
                );
              }).toList(),
            ),
          ],
          
          const SizedBox(height: 16),
          
          // Action buttons
          Row(
            children: [
              if (business.phone != null)
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.phone),
                    label: const Text('Call'),
                    onPressed: () => _makeCall(business.phone!),
                  ),
                ),
              if (business.email != null) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.email),
                    label: const Text('Email'),
                    onPressed: () => _sendEmail(business.email!),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String? value) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
                Text(value),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _makeCall(String phone) async {
    final Uri uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _sendEmail(String email) async {
    final Uri uri = Uri(scheme: 'mailto', path: email);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}
```

---

## 🔄 How the Sync Works

```
ADMIN APP (You)                          GITHUB                          USER APP
    │                                      │                                │
    │ 1. Edit businesses in app            │                                │
    │                                      │                                │
    │ 2. Export DB file (.db)              │                                │
    │    ↓                                 │                                │
    │ 3. Push to GitHub repo               │                                │
    │    ──────────────────────────────────►│                                │
    │                                      │                                │
    │                                      │ 4. User opens app              │
    │                                      │    ↓                           │
    │                                      │ 5. App downloads DB from GitHub│
    │                                      │    ◄───────────────────────────│
    │                                      │                                │
    │                                      │ 6. App replaces local DB       │
    │                                      │ 7. User can search businesses  │
    │                                      │                                │
```

---

## 🔑 GitHub Setup (One-Time)

### 1. Create GitHub Repository
```bash
# Create a new public repository on GitHub
# Name it: business-directory-db
# Make it PUBLIC so users can download without authentication
```

### 2. Configure Admin App
In the admin app's ViewScreen, when you click "Push to Git":
- **Repository URL**: `https://github.com/YOUR_USERNAME/business-directory-db`
- **GitHub Token**: Your Personal Access Token (PAT)
- **Branch**: `main`
- **File to push**: Select "Database Backup"

### 3. Generate GitHub Token
1. Go to GitHub → Settings → Developer Settings → Personal Access Tokens → Tokens (classic)
2. Generate new token (classic)
3. Give it `repo` scope
4. Copy the token - use this in admin app

### 4. Configure User App
In `lib/services/github_sync_service.dart`:
```dart
static const String githubOwner = 'YOUR_USERNAME';
static const String githubRepo = 'business-directory-db';
static const String githubBranch = 'main';
static const String dbFilePath = 'database_backup.db';  // Name of DB file in repo
```

---

## 📋 Features of User App

✅ **Search** by name, phone, email, or tags  
✅ **Filter** by category, sub-category, province, district  
✅ **View** full business details with contact info  
✅ **Call/Email** directly from the app  
✅ **Sync** database from GitHub with one tap  
✅ **Offline** - works without internet after sync  
✅ **Tags** - comma-separated tags for easy discovery  
✅ **Status** - shows if business is active/inactive  

---

## 🚀 How to Build User App

1. **Create new Flutter project**:
```bash
flutter create biz_registry_user
cd biz_registry_user
```

2. **Add dependencies** to `pubspec.yaml`:
```yaml
dependencies:
  sqflite: ^2.3.0
  path: ^1.9.0
  http: ^1.1.0
  path_provider: ^2.1.5
  shared_preferences: ^2.2.2
  url_launcher: ^6.2.5
```

3. **Copy the code** from this guide into the appropriate files

4. **Configure GitHub settings** in `github_sync_service.dart`

5. **Run the app**:
```bash
flutter pub get
flutter run
```

---

## 💡 Key Points

1. **Database file**: The `.db` file is standard SQLite format - can be opened with any SQLite tool
2. **No API key needed for downloads**: GitHub raw file URLs are publicly accessible for public repos
3. **Auto-sync on app start**: Add `_syncService.syncDatabase()` in `main()` to auto-sync
4. **File size**: SQLite database compresses well - typically 1-5 MB for thousands of businesses
5. **Security**: Don't store sensitive data (passwords, tokens) in the database - it's public

---

## 🎨 UI/UX Recommendations

- **Light theme** for better readability
- **Large tap targets** for mobile use
- **Loading indicators** during sync and search
- **Empty states** with helpful messages
- **Pull to refresh** on business list
- **Skeleton loaders** while loading data
- **Dark mode** support for user preference

---

## 📊 Database Schema (Same as Admin App)

The database structure is identical to the admin app:

```sql
CREATE TABLE businesses (
  id            TEXT PRIMARY KEY,
  name          TEXT NOT NULL,
  category      TEXT,
  sub_category  TEXT,
  province      TEXT,
  district      TEXT,
  municipality  TEXT,
  ward          INTEGER,
  tole          TEXT,
  address       TEXT,
  full_address  TEXT,
  phone         TEXT,
  alt_phone     TEXT,
  email         TEXT,
  website       TEXT,
  description   TEXT,
  tags          TEXT,
  photo_path    TEXT,
  password      TEXT,
  created_at    TEXT NOT NULL,
  updated_at    TEXT NOT NULL,
  status        INTEGER NOT NULL DEFAULT 0,
  membership_at TEXT,
  expiry_at     TEXT
);
```

---

# 🆕 MY BUSINESS SECTION ARCHITECTURE

## 🎯 Purpose
Allow business owners to manage their own business profile, view membership status, edit details, and renew membership with payment proof.

---

## 🔐 Business Authentication Flow

```
Home Screen → "My Business" Button → Business Login Screen
  ↓
Enter Business ID + Password
  ↓
Verify credentials against database
  ↓
Success → Business Dashboard Screen
  ├── View Profile (all business details)
  ├── Edit Profile (update information)
  ├── Membership Status (view expiry, renewal date)
  └── Renew Membership (payment form + screenshot upload)
```

---

## 🗄️ New Services

### 1. Business Auth Service (`lib/services/business_auth_service.dart`)

Handles credential verification and session management.

```dart
import '../models/business.dart';
import 'database_service.dart';

class BusinessAuthService {
  final _dbService = DatabaseService();
  Business? _currentBusiness;

  /// Verify business credentials
  Future<AuthResult> verifyCredentials({
    required String businessId,
    required String password,
  }) async {
    try {
      final business = await _dbService.getBusinessById(businessId);
      
      if (business == null) {
        return AuthResult(
          success: false,
          message: 'Business not found. Please check your Business ID.',
        );
      }

      if (business.password == null || business.password!.isEmpty) {
        return AuthResult(
          success: false,
          message: 'No password set for this business. Contact admin.',
        );
      }

      if (business.password != password) {
        return AuthResult(
          success: false,
          message: 'Incorrect password. Please try again.',
        );
      }

      // Login successful
      _currentBusiness = business;
      return AuthResult(
        success: true,
        message: 'Login successful!',
        business: business,
      );
    } catch (e) {
      return AuthResult(
        success: false,
        message: 'Login failed: $e',
      );
    }
  }

  /// Get currently logged-in business
  Business? getCurrentBusiness() => _currentBusiness;

  /// Logout
  void logout() {
    _currentBusiness = null;
  }
}

class AuthResult {
  final bool success;
  final String message;
  final Business? business;

  AuthResult({
    required this.success,
    required this.message,
    this.business,
  });
}
```

### 2. Business Management Service (`lib/services/business_management_service.dart`)

Handles profile updates, membership renewal, and payment proof.

```dart
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:image_picker/image_picker.dart';
import '../models/business.dart';
import 'database_service.dart';

class BusinessManagementService {
  final _dbService = DatabaseService();

  /// Update business details
  Future<UpdateResult> updateBusiness({
    required String businessId,
    required Map<String, dynamic> updates,
  }) async {
    try {
      final business = await _dbService.getBusinessById(businessId);
      if (business == null) {
        return UpdateResult(success: false, message: 'Business not found');
      }

      final db = await _dbService.database;
      updates['updated_at'] = DateTime.now().toIso8601String();
      updates['id'] = businessId; // Ensure ID doesn't change

      await db.update(
        'businesses',
        updates,
        where: 'id = ?',
        whereArgs: [businessId],
      );

      return UpdateResult(
        success: true,
        message: 'Business updated successfully!',
      );
    } catch (e) {
      return UpdateResult(success: false, message: 'Update failed: $e');
    }
  }

  /// Change business password
  Future<UpdateResult> changePassword({
    required String businessId,
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      final business = await _dbService.getBusinessById(businessId);
      
      if (business == null || business.password != oldPassword) {
        return UpdateResult(success: false, message: 'Incorrect old password');
      }

      final db = await _dbService.database;
      await db.update(
        'businesses',
        {'password': newPassword},
        where: 'id = ?',
        whereArgs: [businessId],
      );

      return UpdateResult(success: true, message: 'Password changed successfully!');
    } catch (e) {
      return UpdateResult(success: false, message: 'Password change failed: $e');
    }
  }

  /// Save payment proof image
  Future<String?> savePaymentProof({
    required String businessId,
    required String imagePath,
  }) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final proofDir = Directory('${appDir.path}/payment_proofs');
      
      if (!await proofDir.exists()) {
        await proofDir.create(recursive: true);
      }

      final fileName = '${businessId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final proofFile = File('${proofDir.path}/$fileName');
      
      await File(imagePath).copy(proofFile.path);
      return proofFile.path;
    } catch (e) {
      print('Error saving payment proof: $e');
      return null;
    }
  }

  /// Submit renewal with payment proof
  Future<UpdateResult> submitRenewal({
    required String businessId,
    required double amount,
    required String paymentDate,
    required String proofImagePath,
    String? note,
  }) async {
    try {
      // Save payment proof
      final proofPath = await savePaymentProof(
        businessId: businessId,
        imagePath: proofImagePath,
      );

      if (proofPath == null) {
        return UpdateResult(success: false, message: 'Failed to save payment proof');
      }

      // NOTE: For now, we'll store renewal info locally
      // In future: Send email to admin with payment proof
      // For now: Just update the business record
      
      final business = await _dbService.getBusinessById(businessId);
      if (business == null) {
        return UpdateResult(success: false, message: 'Business not found');
      }

      // Calculate new expiry (1 year from payment date)
      final paymentDateTime = DateTime.parse(paymentDate);
      final newExpiry = DateTime(
        paymentDateTime.year + 1,
        paymentDateTime.month,
        paymentDateTime.day,
      );

      final db = await _dbService.database;
      await db.update(
        'businesses',
        {
          'status': 1,
          'membership_at': paymentDate,
          'expiry_at': newExpiry.toIso8601String().split('T').first,
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [businessId],
      );

      return UpdateResult(
        success: true,
        message: 'Renewal submitted successfully! Payment proof saved.',
      );
    } catch (e) {
      return UpdateResult(success: false, message: 'Renewal failed: $e');
    }
  }
}

class UpdateResult {
  final bool success;
  final String message;

  UpdateResult({required this.success, required this.message});
}
```

---

## 🖥️ New Screens

### 1. My Business Entry Screen (`lib/screens/my_business_entry_screen.dart`)

Entry point accessible from home screen header.

```dart
import 'package:flutter/material.dart';
import 'business_login_screen.dart';

class MyBusinessEntryScreen extends StatelessWidget {
  const MyBusinessEntryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Business'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Colors.blue, Colors.purple],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.business_center_rounded,
                  size: 50,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'Manage Your Business',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Enter your Business ID and Password to access your business profile, edit details, and renew membership.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const BusinessLoginScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.login),
                  label: const Text('Login to My Business'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

### 2. Business Login Screen (`lib/screens/business_login_screen.dart`)

ID + Password verification screen.

```dart
import 'package:flutter/material.dart';
import '../services/business_auth_service.dart';
import 'business_dashboard_screen.dart';

class BusinessLoginScreen extends StatefulWidget {
  const BusinessLoginScreen({super.key});

  @override
  State<BusinessLoginScreen> createState() => _BusinessLoginScreenState();
}

class _BusinessLoginScreenState extends State<BusinessLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _idController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = BusinessAuthService();
  bool _isLoading = false;
  bool _obscurePassword = true;

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final result = await _authService.verifyCredentials(
      businessId: _idController.text.trim(),
      password: _passwordController.text,
    );

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (result.success && result.business != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => BusinessDashboardScreen(business: result.business!),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Business Login'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const Text(
                  'Enter Your Business Credentials',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 32),
                TextFormField(
                  controller: _idController,
                  decoration: const InputDecoration(
                    labelText: 'Business ID',
                    hintText: 'e.g., BIZ-A3F9K2',
                    prefixIcon: Icon(Icons.badge),
                    border: OutlineInputBorder(),
                  ),
                  textCapitalization: TextCapitalization.characters,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your Business ID';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    hintText: 'Enter your password',
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() => _obscurePassword = !_obscurePassword);
                      },
                    ),
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your password';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _login,
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Login'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```

### 3. Business Dashboard Screen (`lib/screens/business_dashboard_screen.dart`)

Main profile management screen.

```dart
import 'package:flutter/material.dart';
import '../models/business.dart';
import 'edit_business_screen.dart';
import 'membership_screen.dart';

class BusinessDashboardScreen extends StatelessWidget {
  final Business business;

  const BusinessDashboardScreen({super.key, required this.business});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(business.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Business Info Card
          _buildInfoCard(),
          const SizedBox(height: 24),
          
          // Action Buttons
          _buildActionButton(
            context,
            icon: Icons.edit,
            title: 'Edit Business Details',
            subtitle: 'Update contact info, address, description',
            color: Colors.blue,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EditBusinessScreen(business: business),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          _buildActionButton(
            context,
            icon: Icons.membership,
            title: 'View Membership Status',
            subtitle: 'Check expiry date, renew membership',
            color: Colors.green,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MembershipScreen(business: business),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          _buildActionButton(
            context,
            icon: Icons.lock_reset,
            title: 'Change Password',
            subtitle: 'Update your business password',
            color: Colors.purple,
            onTap: () {
              // TODO: Implement password change dialog
            },
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.verified_user, color: Colors.blue.shade700),
              const SizedBox(width: 8),
              const Text(
                'Business Profile',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const Divider(height: 24),
          _buildInfoRow('ID', business.id),
          const SizedBox(height: 8),
          _buildInfoRow('Category', business.category),
          const SizedBox(height: 8),
          _buildInfoRow('Phone', business.phone),
          const SizedBox(height: 8),
          _buildInfoRow('Email', business.email),
          const SizedBox(height: 8),
          _buildInfoRow(
            'Status',
            business.isActive ? 'Active' : 'Inactive',
            valueColor: business.isActive ? Colors.green : Colors.red,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String? value, {Color? valueColor}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value ?? 'Not set',
            style: TextStyle(
              color: valueColor ?? Colors.black87,
              fontWeight: valueColor != null ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
```

---

## 🔄 User Flow

### Accessing My Business:
1. User opens app → Home Screen
2. User taps "My Business" button in header
3. App shows entry screen with info
4. User taps "Login to My Business"
5. User enters Business ID + Password
6. App verifies credentials against database
7. If valid → Business Dashboard opens
8. If invalid → Error message shown

### Editing Business:
1. From Dashboard → Tap "Edit Business Details"
2. Edit form opens with current data pre-filled
3. User makes changes
4. User taps "Save"
5. App updates database
6. Success message shown
7. **Future**: Email notification sent to admin

### Renewing Membership:
1. From Dashboard → Tap "View Membership Status"
2. Membership screen shows current status & expiry
3. User taps "Renew Membership"
4. Payment form opens with:
   - Amount field
   - Payment date picker
   - Screenshot upload (camera/gallery)
   - Optional note
5. User submits renewal
6. App saves payment proof
7. App updates membership dates
8. **Future**: Email with payment proof sent to admin

---

## 📝 Implementation Steps

### Phase 1: Database & Models
1. Add `password` column to user app database schema
2. Update `Business` model to include `password` field
3. Update database migration for existing users

### Phase 2: Services
4. Create `BusinessAuthService`
5. Create `BusinessManagementService`
6. Add image_picker dependency for payment proofs

### Phase 3: Screens
7. Create `MyBusinessEntryScreen`
8. Create `BusinessLoginScreen`
9. Create `BusinessDashboardScreen`
10. Create `EditBusinessScreen`
11. Create `MembershipScreen`
12. Create `RenewalPaymentScreen`

### Phase 4: Integration
13. Add "My Business" button to home screen header
14. Wire up navigation routes
15. Test credential verification flow
16. Test profile editing flow
17. Test membership renewal flow

### Phase 5: Email Integration (Future)
18. Integrate email service (SMTP/SendGrid)
19. Send email on profile update
20. Send email on renewal with payment proof attached

---

## 🎨 UI/UX Guidelines for My Business

- **Clean, professional design** - businesses trust the app with their data
- **Clear error messages** - explain exactly what went wrong
- **Loading indicators** - show progress during verification and updates
- **Confirmation dialogs** - confirm before saving changes
- **Success feedback** - show clear success messages after actions
- **Secure password input** - hide password by default, show/hide toggle
- **Membership countdown** - show days remaining until expiry
- **Easy photo upload** - camera and gallery options for payment proof

---

**This completes the My Business architecture! The user app will now support both directory browsing AND business profile management.** 🚀
