import 'package:flutter_test/flutter_test.dart';
import 'package:biz_registry_user/models/business.dart';

void main() {
  group('Business Model Tests', () {
    test('should create Business fromMap', () {
      final map = {
        'id': 'test-123',
        'name': 'Test Business',
        'category': 'Restaurant',
        'sub_category': 'Fine Dining',
        'province': 'Bagmati',
        'district': 'Kathmandu',
        'municipality': 'Kathmandu Metropolitan',
        'ward': 5,
        'tole': 'Durbar Marg',
        'address': 'Durbar Marg, Kathmandu',
        'full_address': 'Durbar Marg, Kathmandu Metropolitan, Kathmandu, Bagmati',
        'phone': '01-4444444',
        'alt_phone': '9841234567',
        'email': 'test@business.com',
        'website': 'https://testbusiness.com',
        'description': 'A test business',
        'tags': 'restaurant,veg,parking',
        'created_at': '2024-01-01T00:00:00',
        'updated_at': '2024-01-02T00:00:00',
        'status': 1,
        'membership_at': '2024-01-01',
        'expiry_at': '2025-01-01',
      };

      final business = Business.fromMap(map);

      expect(business.id, 'test-123');
      expect(business.name, 'Test Business');
      expect(business.category, 'Restaurant');
      expect(business.subCategory, 'Fine Dining');
      expect(business.province, 'Bagmati');
      expect(business.district, 'Kathmandu');
      expect(business.municipality, 'Kathmandu Metropolitan');
      expect(business.ward, 5);
      expect(business.tole, 'Durbar Marg');
      expect(business.phone, '01-4444444');
      expect(business.altPhone, '9841234567');
      expect(business.email, 'test@business.com');
      expect(business.website, 'https://testbusiness.com');
      expect(business.description, 'A test business');
      expect(business.tags, 'restaurant,veg,parking');
      expect(business.status, 1);
    });

    test('should handle missing optional fields', () {
      final map = {
        'id': 'test-456',
        'name': 'Minimal Business',
        'status': 0,
      };

      final business = Business.fromMap(map);

      expect(business.id, 'test-456');
      expect(business.name, 'Minimal Business');
      expect(business.category, isNull);
      expect(business.province, isNull);
      expect(business.status, 0);
      expect(business.isActive, isFalse);
    });

    test('should default status to 1 (active) if not provided', () {
      final map = {
        'id': 'test-789',
        'name': 'Active Business',
      };

      final business = Business.fromMap(map);

      expect(business.status, 1);
      expect(business.isActive, isTrue);
    });

    test('isActive should return true when status is 1', () {
      final business = Business(
        id: 'test-1',
        name: 'Active Biz',
        status: 1,
      );

      expect(business.isActive, isTrue);
    });

    test('isActive should return false when status is 0', () {
      final business = Business(
        id: 'test-2',
        name: 'Inactive Biz',
        status: 0,
      );

      expect(business.isActive, isFalse);
    });

    test('formattedAddress should combine address parts', () {
      final business = Business(
        id: 'test-1',
        name: 'Test',
        tole: 'Durbar Marg',
        municipality: 'Kathmandu',
        district: 'Kathmandu',
        province: 'Bagmati',
      );

      expect(
        business.formattedAddress,
        'Durbar Marg, Kathmandu, Kathmandu, Bagmati',
      );
    });

    test('formattedAddress should skip null parts', () {
      final business = Business(
        id: 'test-1',
        name: 'Test',
        province: 'Bagmati',
      );

      expect(business.formattedAddress, 'Bagmati');
    });

    test('tagList should split tags by comma', () {
      final business = Business(
        id: 'test-1',
        name: 'Test',
        tags: 'restaurant,veg,parking',
      );

      expect(business.tagList, ['restaurant', 'veg', 'parking']);
    });

    test('tagList should return empty list when tags is null', () {
      final business = Business(
        id: 'test-1',
        name: 'Test',
      );

      expect(business.tagList, isEmpty);
    });

    test('tagList should trim whitespace from tags', () {
      final business = Business(
        id: 'test-1',
        name: 'Test',
        tags: 'restaurant, veg , parking',
      );

      expect(business.tagList, ['restaurant', 'veg', 'parking']);
    });

    test('toString should return readable format', () {
      final business = Business(
        id: 'test-1',
        name: 'Test Business',
        category: 'Restaurant',
      );

      expect(
        business.toString(),
        'Business(id: test-1, name: Test Business, category: Restaurant)',
      );
    });

    test('equality should be based on id', () {
      final business1 = Business(id: 'test-1', name: 'Business 1');
      final business2 = Business(id: 'test-1', name: 'Business 2');
      final business3 = Business(id: 'test-2', name: 'Business 1');

      expect(business1 == business2, isTrue);
      expect(business1 == business3, isFalse);
    });

    test('copyWith should create modified copy', () {
      final original = Business(
        id: 'test-1',
        name: 'Original',
        status: 1,
      );

      final modified = original.copyWith(name: 'Modified', status: 0);

      expect(modified.id, 'test-1');
      expect(modified.name, 'Modified');
      expect(modified.status, 0);
    });
  });
}
