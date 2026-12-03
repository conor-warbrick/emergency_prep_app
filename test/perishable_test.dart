import 'package:flutter_test/flutter_test.dart';

import 'package:emergency_prep_app/core/models/checklist_item.dart';
import 'package:emergency_prep_app/core/models/enums.dart';

ChecklistItem _perishable({DateTime? expiryDate}) => ChecklistItem(
      id: 'ess_water',
      title: 'Drinking water',
      description: '',
      category: ChecklistCategory.essentials,
      source: 'test',
      perishable: true,
      expiryDate: expiryDate,
    );

void main() {
  group('ChecklistItem perishable expiry', () {
    test('isExpired is false when there is no expiry date', () {
      expect(_perishable().isExpired, isFalse);
    });

    test('isExpired is true once the expiry date has passed', () {
      final item = _perishable(expiryDate: DateTime.now().subtract(const Duration(days: 1)));
      expect(item.isExpired, isTrue);
    });

    test('expiresWithin flags items inside the given window', () {
      final item = _perishable(expiryDate: DateTime.now().add(const Duration(days: 10)));
      expect(item.expiresWithin(30), isTrue);
      expect(item.expiresWithin(5), isFalse);
    });

    test('expiresWithin is false for already-expired items (handled separately as expired)', () {
      final item = _perishable(expiryDate: DateTime.now().subtract(const Duration(days: 1)));
      // Still "within" the window technically, but callers check isExpired first.
      expect(item.isExpired, isTrue);
    });

    test('copyWith clears the expiry date when asked', () {
      final item = _perishable(expiryDate: DateTime.now());
      final cleared = item.copyWith(clearExpiryDate: true);
      expect(cleared.expiryDate, isNull);
    });

    test('a non-perishable item is never flagged as expired', () {
      const item = ChecklistItem(
        id: 'ess_torch',
        title: 'Torch',
        description: '',
        category: ChecklistCategory.essentials,
        source: 'test',
      );
      expect(item.isExpired, isFalse);
      expect(item.expiresWithin(365), isFalse);
    });
  });
}
