/// Admin app field definitions matching the admin app structure.
class AdminFields {
  /// Exact database column names from admin app.
  static const String columnId = 'id';
  static const String columnName = 'name';
  static const String columnCategory = 'category';
  static const String columnSubCategory = 'sub_category';
  static const String columnProvince = 'province';
  static const String columnDistrict = 'district';
  static const String columnMunicipality = 'municipality';
  static const String columnWard = 'ward';
  static const String columnTole = 'tole';
  static const String columnAddress = 'address';
  static const String columnFullAddress = 'full_address';
  static const String columnPhone = 'phone';
  static const String columnAltPhone = 'alt_phone';
  static const String columnEmail = 'email';
  static const String columnWebsite = 'website';
  static const String columnDescription = 'description';
  static const String columnTags = 'tags';
  static const String columnCreatedAt = 'created_at';
  static const String columnUpdatedAt = 'updated_at';
  static const String columnStatus = 'status';
  static const String columnMembershipAt = 'membership_at';
  static const String columnExpiryAt = 'expiry_at';

  /// Database file name from admin app.
  static const String databaseFileName = 'main_db.db';

  /// Status values
  static const int statusInactive = 0;
  static const int statusActive = 1;
}
