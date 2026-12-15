import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:free_map/free_map.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:hotel_reservation_app/map_screen.dart';
import 'package:hotel_reservation_app/services/hotel_service.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late HotelService hotelService;

  // Initialize dotenv before running the tests.
  setUpAll(() async {
    dotenv.loadFromString(envString: 'MAPTILER_KEY=test_key');
  });

  // Initialize fake Firestore before each test.
  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    hotelService = HotelService(firestore: fakeFirestore);
  });

  Widget createTestWidget() {
    return MaterialApp(
      home: MapScreen(hotelService: hotelService, enableTiles: false),
    );
  }

  group('Map Screen Tests', () {
    // TC-MAP-001
    testWidgets('TC-MAP-001: Map Screen loads successfully', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Hotel Map'), findsOneWidget);
    });

    // TC-MAP-002
    testWidgets('TC-MAP-002: App bar displays correct title', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Hotel Map'), findsOneWidget);
    });

    // TC-MAP-003
    testWidgets('TC-MAP-003: Search field is displayed', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.byType(TextField), findsOneWidget);
    });

    // TC-MAP-004
    testWidgets('TC-MAP-004: Search hint is displayed', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Search a place by name'), findsOneWidget);
    });

    // TC-MAP-005
    testWidgets('TC-MAP-005: FCSIT button is displayed', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Go to FCSIT'), findsOneWidget);
    });

    // TC-MAP-006
    testWidgets('TC-MAP-006: Zoom button is displayed', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Zoom in'), findsOneWidget);
    });

    // TC-MAP-007
    testWidgets('TC-MAP-007: Rotate button is displayed', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Rotate 45°'), findsOneWidget);
    });

    // TC-MAP-008
    testWidgets('TC-MAP-008: Locate Me button is displayed', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Locate me'), findsOneWidget);
    });

    // TC-MAP-009
    testWidgets('TC-MAP-009: Map widget is displayed', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.byType(FlutterMap), findsOneWidget);
    });

    // TC-MAP-010
    testWidgets('TC-MAP-010: Empty hotel message is displayed', (tester) async {
      await tester.pumpWidget(createTestWidget());

      await tester.pump();
      await tester.pump();

      expect(find.text('No hotels available yet.'), findsOneWidget);
    });

    // TC-MAP-011
    testWidgets('TC-MAP-011: Hotel marker appears from Firestore', (
      tester,
    ) async {
      await fakeFirestore.collection('hotels').add({
        'name': 'Test Hotel',
        'address': 'Kuching, Sarawak',
        'latitude': 1.4684,
        'longitude': 110.4290,
      });

      await tester.pumpWidget(createTestWidget());

      await tester.pump();
      await tester.pump();

      expect(find.text('Test Hotel'), findsOneWidget);
    });

    // TC-MAP-012
    testWidgets('TC-MAP-012: Multiple hotel markers are displayed', (
      tester,
    ) async {
      await fakeFirestore.collection('hotels').add({
        'name': 'Hotel One',
        'address': 'Kuching',
        'latitude': 1.4684,
        'longitude': 110.4290,
      });

      await fakeFirestore.collection('hotels').add({
        'name': 'Hotel Two',
        'address': 'Kuching',
        'latitude': 1.4720,
        'longitude': 110.4340,
      });

      await tester.pumpWidget(createTestWidget());

      await tester.pump();
      await tester.pump();

      expect(find.text('Hotel One'), findsOneWidget);
      expect(find.text('Hotel Two'), findsOneWidget);
    });

    // TC-MAP-013
    testWidgets('TC-MAP-013: Tapping hotel marker shows details', (
      tester,
    ) async {
      await fakeFirestore.collection('hotels').add({
        'name': 'Test Hotel',
        'address': 'Kuching, Sarawak',
        'latitude': 1.4684,
        'longitude': 110.4290,
      });

      await tester.pumpWidget(createTestWidget());

      await tester.pump();
      await tester.pump();

      await tester.tap(find.text('Test Hotel'));
      await tester.pumpAndSettle();

      expect(find.text('Kuching, Sarawak'), findsOneWidget);
    });

    // TC-MAP-014
    testWidgets('TC-MAP-014: Empty search shows validation message', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget());

      await tester.tap(find.byIcon(Icons.search).last);
      await tester.pump();

      expect(find.text('Please enter a place name.'), findsOneWidget);
    });

    // TC-MAP-015
    testWidgets('TC-MAP-015: Search field accepts user input', (tester) async {
      await tester.pumpWidget(createTestWidget());

      await tester.enterText(find.byType(TextField), 'Vivacity Megamall');

      expect(find.text('Vivacity Megamall'), findsOneWidget);
    });
  });
}
