import 'dart:io';
import 'package:path_provider/path_provider.dart';
// import '../models/business.dart';
import 'database_service.dart';

/// Result of an update operation
class UpdateResult {
  final bool success;
  final String message;

  UpdateResult({required this.success, required this.message});
}

/// Service for business profile management
class BusinessManagementService {
  final _dbService = DatabaseService.instance;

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

      return UpdateResult(
          success: true, message: 'Password changed successfully!');
    } catch (e) {
      return UpdateResult(
          success: false, message: 'Password change failed: $e');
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

      final fileName =
          '${businessId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final proofFile = File('${proofDir.path}/$fileName');

      await File(imagePath).copy(proofFile.path);
      return proofFile.path;
    } catch (e) {
      // print('Error saving payment proof: $e');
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
        return UpdateResult(
            success: false, message: 'Failed to save payment proof');
      }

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
