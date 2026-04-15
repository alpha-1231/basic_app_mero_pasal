import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/business.dart';
import '../theme/app_theme.dart';
import 'renewal_payment_screen.dart';

class MembershipScreen extends StatelessWidget {
  final Business business;

  const MembershipScreen({super.key, required this.business});

  @override
  Widget build(BuildContext context) {
    final isExpired = _isExpired();
    final daysUntilExpiry = _daysUntilExpiry();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Membership Status'),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.bgBlue, Color(0xFFF0F4FA)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildStatusCard(isExpired, daysUntilExpiry),
            const SizedBox(height: 24),
            _buildInfoSection(),
            const SizedBox(height: 24),
            if (isExpired || daysUntilExpiry <= 30)
              _buildRenewalButton(context),
          ],
        ),
      ),
    );
  }

  bool _isExpired() {
    if (business.expiryAt == null) return false;
    try {
      final expiryDate = DateTime.parse(business.expiryAt!);
      return expiryDate.isBefore(DateTime.now());
    } catch (e) {
      return false;
    }
  }

  int _daysUntilExpiry() {
    if (business.expiryAt == null) return -1;
    try {
      final expiryDate = DateTime.parse(business.expiryAt!);
      final now = DateTime.now();
      return expiryDate.difference(now).inDays;
    } catch (e) {
      return -1;
    }
  }

  Widget _buildStatusCard(bool isExpired, int daysUntilExpiry) {
    Color statusColor;
    String statusText;
    IconData statusIcon;

    if (isExpired) {
      statusColor = AppColors.error;
      statusText = 'Membership Expired';
      statusIcon = Icons.error_outline_rounded;
    } else if (daysUntilExpiry <= 30) {
      statusColor = AppColors.warning;
      statusText = 'Expiring Soon';
      statusIcon = Icons.warning_amber_rounded;
    } else {
      statusColor = AppColors.success;
      statusText = 'Active Membership';
      statusIcon = Icons.check_circle_outline_rounded;
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: statusColor.withValues(alpha: 0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(statusIcon, color: statusColor, size: 48),
          const SizedBox(height: 16),
          Text(
            statusText,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: statusColor,
            ),
          ),
          if (!isExpired && daysUntilExpiry > 0) ...[
            const SizedBox(height: 8),
            Text(
              '$daysUntilExpiry days remaining',
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.creamBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Membership Details',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const Divider(height: 24),
          _buildDetailRow(
            'Business ID',
            business.id,
          ),
          const SizedBox(height: 12),
          _buildDetailRow(
            'Membership Start',
            business.membershipAt != null
                ? DateFormat('MMM dd, yyyy').format(DateTime.parse(business.membershipAt!))
                : 'Not set',
          ),
          const SizedBox(height: 12),
          _buildDetailRow(
            'Expiry Date',
            business.expiryAt != null
                ? DateFormat('MMM dd, yyyy').format(DateTime.parse(business.expiryAt!))
                : 'Not set',
          ),
          const SizedBox(height: 12),
          _buildDetailRow(
            'Status',
            business.isActive ? 'Active' : 'Inactive',
            valueColor: business.isActive ? AppColors.success : AppColors.error,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? AppColors.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildRenewalButton(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          const Text(
            'Your membership needs renewal',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RenewalPaymentScreen(business: business),
                ),
              );
            },
            icon: const Icon(Icons.payment_rounded),
            label: const Text(
              'Renew Now',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 32,
                vertical: 16,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
