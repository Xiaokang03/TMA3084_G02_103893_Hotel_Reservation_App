import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

import 'package:hotel_reservation_app/service_page.dart';
import 'package:hotel_reservation_app/services/firestore_service.dart';

void main() {
  group('ServicePage Tests', () {
    late FakeFirebaseFirestore fakeFirestore;
    late FirestoreService firestoreService;

    setUp(() {
      fakeFirestore = FakeFirebaseFirestore();
      firestoreService = FirestoreService(firestore: fakeFirestore);
    });

    Future<void> pumpServicePage(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(home: ServicePage(firestoreService: firestoreService)),
      );

      await tester.pumpAndSettle();
    }

    testWidgets('displays the service page', (tester) async {
      await pumpServicePage(tester);

      expect(find.byType(Scaffold), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsOneWidget);
    });

    testWidgets('displays an existing service', (tester) async {
      await fakeFirestore.collection('services').add({
        'title': 'Swimming Pool',
        'description': 'Enjoy the swimming pool',
        'icon': 'pool',
      });

      await pumpServicePage(tester);

      expect(find.text('Swimming Pool'), findsOneWidget);
      expect(find.text('Enjoy the swimming pool'), findsOneWidget);
    });

    testWidgets('opens the add service form', (tester) async {
      await pumpServicePage(tester);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.byType(TextField), findsWidgets);
    });
  });
}
