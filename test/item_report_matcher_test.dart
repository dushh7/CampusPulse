import 'package:campus_pulse/features/lost_items/services/item_report_matcher.dart';
import 'package:campus_pulse/models/item_report_draft.dart';
import 'package:campus_pulse/models/item_report_record.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ranks same-category text and location matches first', () {
    final lost = _report(
      id: 'lost',
      type: ItemReportType.lost,
      name: 'Blue campus backpack',
      category: 'Bags',
      location: 'Main library',
    );
    final closeFound = _report(
      id: 'close',
      type: ItemReportType.found,
      name: 'Blue campus backpack',
      category: 'Bags',
      location: 'Main library',
    );
    final weakerFound = _report(
      id: 'weak',
      type: ItemReportType.found,
      name: 'Small black wallet',
      category: 'Bags',
      location: 'Science hall',
    );

    final matches = ItemReportMatcher.rank([lost, weakerFound, closeFound]);

    expect(matches, hasLength(2));
    expect(matches.first.foundReport.id, 'close');
    expect(matches.first.score, greaterThan(matches.last.score));
  });

  test('does not pair reports of the same type or unrelated reports', () {
    final lost = _report(
      id: 'lost',
      type: ItemReportType.lost,
      name: 'Blue backpack',
      category: 'Bags',
      location: 'Main library',
    );
    final unrelatedFound = _report(
      id: 'found',
      type: ItemReportType.found,
      name: 'Calculator',
      category: 'Electronics',
      location: 'Science hall',
    );
    final otherLost = _report(
      id: 'other-lost',
      type: ItemReportType.lost,
      name: 'Blue backpack',
      category: 'Bags',
      location: 'Main library',
    );

    expect(ItemReportMatcher.rank([lost, unrelatedFound, otherLost]), isEmpty);
  });
}

ItemReportRecord _report({
  required String id,
  required ItemReportType type,
  required String name,
  required String category,
  required String location,
}) {
  final eventDate = DateTime(2026, 12, 20);
  return ItemReportRecord(
    id: id,
    type: type,
    name: name,
    category: category,
    description: 'Report description',
    eventDate: eventDate,
    location: location,
    status: 'open',
    createdAt: eventDate,
  );
}
