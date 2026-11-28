import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/room_list_page.dart';
import 'package:hotel_reservation_app/room_type.dart';

Future<void> pumpRooms(WidgetTester tester) async {
  await tester.pumpWidget(
    const MaterialApp(
      home: RoomListPage(
        preferred: RoomPreference.family,
        guests: 4,
        checkIn: '20/12/2026',
      ),
    ),
  );
}

List<ExpansionPanel> panels(WidgetTester tester) {
  return tester
      .widget<ExpansionPanelList>(find.byType(ExpansionPanelList))
      .children;
}

void main() {
  testWidgets('preferred room is expanded initially', (tester) async {
    await pumpRooms(tester);

    expect(panels(tester).map((panel) => panel.isExpanded), [
      false,
      false,
      true,
    ]);
  });

  testWidgets('tapping a collapsed header opens that panel', (tester) async {
    await pumpRooms(tester);

    await tester.tap(find.text('Single Room'));
    await tester.pumpAndSettle();

    expect(panels(tester).map((panel) => panel.isExpanded), [
      true,
      false,
      true,
    ]);
  });
}
