import '../models/business.dart';
import 'database_service.dart';

/// Authentication result for business login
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

/// Service for business authentication (login/logout)
class BusinessAuthService {
  final _dbService = DatabaseService.instance;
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

  /// Check if user is logged in
  bool isLoggedIn() => _currentBusiness != null;
}
