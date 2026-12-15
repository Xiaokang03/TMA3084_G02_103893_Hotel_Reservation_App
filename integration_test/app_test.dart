import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:hotel_reservation_app/map_screen.dart';
import 'package:hotel_reservation_app/services/hotel_service.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Hotel map loads hotels and displays hotel details', (
    tester,
  ) async {
    // Load environment variables.
    await dotenv.load(fileName: '.env');

    // Create fake Firestore.
    final fakeFirestore = FakeFirebaseFirestore();

    // Add a sample hotel.
    await fakeFirestore.collection('hotels').doc('test-hotel').set({
      'name': 'Test Hotel',
      'address': 'Kuching, Sarawak',
      // Keep the fixture inside the map's initial FCSIT viewport so the
      // marker is rendered and can be tapped without panning the map.
      'latitude': 1.4684,
      'longitude': 110.4290,
    });

    // Create hotel service using fake Firestore.
    final hotelService = HotelService(firestore: fakeFirestore);

    // Check whether hotel data is retrieved.
    final hotels = await hotelService.getHotels().first;

    expect(hotels.length, 1);
    expect(hotels.first.name, 'Test Hotel');

    // Open the hotel map.
    await tester.pumpWidget(
      MaterialApp(
        home: MapScreen(hotelService: hotelService, enableTiles: false),
      ),
    );

    await tester.pumpAndSettle();

    // Check map screen.
    expect(find.text('Hotel Map'), findsOneWidget);

    // Check hotel marker.
    expect(find.text('Test Hotel'), findsOneWidget);

    // Tap hotel marker.
    await tester.tap(find.text('Test Hotel'));
    await tester.pumpAndSettle();

    // Check hotel details.
    expect(find.text('Kuching, Sarawak'), findsOneWidget);
    expect(find.text('Latitude:'), findsOneWidget);
    expect(find.text('Longitude:'), findsOneWidget);
    expect(find.text('View on Map'), findsOneWidget);
  });
}
