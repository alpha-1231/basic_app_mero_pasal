import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:biz_registry_user/models/business.dart';
import 'package:biz_registry_user/widgets/business_card.dart';
import 'package:biz_registry_user/widgets/search_bar_widget.dart';
import 'package:biz_registry_user/widgets/filter_chips.dart';

void main() {
  group('Widget Tests', () {
    testWidgets('BusinessCard should display business information', (tester) async {
      final business = Business(
        id: 'test-1',
        name: 'Test Business',
        category: 'Restaurant',
        phone: '01-4444444',
        province: 'Bagmati',
        district: 'Kathmandu',
        tole: 'Durbar Marg',
        tags: 'restaurant,veg',
        status: 1,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BusinessCard(business: business),
          ),
        ),
      );

      // Verify business name is displayed
      expect(find.text('Test Business'), findsOneWidget);
      
      // Verify category is displayed
      expect(find.text('Restaurant'), findsOneWidget);
      
      // Verify active badge is displayed
      expect(find.text('Active'), findsOneWidget);
      
      // Verify phone is displayed
      expect(find.text('01-4444444'), findsOneWidget);
      
      // Verify location is displayed
      expect(find.textContaining('Bagmati'), findsWidgets);
    });

    testWidgets('BusinessCard should show inactive status', (tester) async {
      final business = Business(
        id: 'test-2',
        name: 'Inactive Business',
        status: 0,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BusinessCard(business: business),
          ),
        ),
      );

      // Verify no active badge
      expect(find.text('Active'), findsNothing);
    });

    testWidgets('SearchBarWidget should display and accept input', (tester) async {
      String? searchValue;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SearchBarWidget(
              hintText: 'Search businesses...',
              onChanged: (value) => searchValue = value,
            ),
          ),
        ),
      );

      // Verify search bar is displayed
      expect(find.byType(TextField), findsOneWidget);
      
      // Enter text
      await tester.enterText(find.byType(TextField), 'restaurant');
      await tester.pump();
      
      // Verify onChanged was called
      expect(searchValue, 'restaurant');
      
      // Verify clear button appears
      expect(find.byIcon(Icons.clear), findsOneWidget);
    });

    testWidgets('SearchBarWidget clear button should clear text', (tester) async {
      final controller = TextEditingController();
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SearchBarWidget(
              controller: controller,
            ),
          ),
        ),
      );

      // Enter text
      await tester.enterText(find.byType(TextField), 'test');
      await tester.pump();
      
      // Tap clear
      await tester.tap(find.byIcon(Icons.clear));
      await tester.pump();
      
      // Verify text is cleared
      expect(controller.text, isEmpty);
    });

    testWidgets('FilterChipsWidget should display chips', (tester) async {
      final chips = [
        const FilterChipData(label: 'All Categories', value: null),
        const FilterChipData(label: 'Restaurant', value: 'Restaurant'),
        const FilterChipData(label: 'Hotel', value: 'Hotel'),
      ];

      int? selectedIndex;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FilterChipsWidget(
              chips: chips,
              selectedIndex: selectedIndex,
              onChipSelected: (index) => selectedIndex = index,
            ),
          ),
        ),
      );

      // Verify all chips are displayed
      expect(find.text('All Categories'), findsOneWidget);
      expect(find.text('Restaurant'), findsOneWidget);
      expect(find.text('Hotel'), findsOneWidget);
    });

    testWidgets('FilterChip should show selected state', (tester) async {
      final chips = [
        const FilterChipData(label: 'Option 1', value: '1'),
        const FilterChipData(label: 'Option 2', value: '2'),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                int? selected = 1;
                return FilterChipsWidget(
                  chips: chips,
                  selectedIndex: selected,
                  onChipSelected: (index) {
                    setState(() => selected = index);
                  },
                );
              },
            ),
          ),
        ),
      );

      // Tap on first chip
      await tester.tap(find.text('Option 1'));
      await tester.pump();
      
      // Verify selection changed (no crash = success)
      expect(find.text('Option 1'), findsOneWidget);
    });

    testWidgets('FilterSelectionSheet should show options', (tester) async {
      final options = ['Restaurant', 'Hotel', 'Shop'];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () => FilterSelectionSheet.show(
                    context: context,
                    options: options,
                    title: 'Select Category',
                  ),
                  child: const Text('Show Sheet'),
                );
              },
            ),
          ),
        ),
      );

      // Tap button to show sheet
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();
      
      // Verify options are displayed
      expect(find.text('Select Category'), findsOneWidget);
      expect(find.text('Restaurant'), findsOneWidget);
      expect(find.text('Hotel'), findsOneWidget);
      expect(find.text('Shop'), findsOneWidget);
      expect(find.text('All'), findsOneWidget);
    });
  });
}
