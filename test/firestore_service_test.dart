import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:hotel_reservation_app/models/service_model.dart';
import 'package:hotel_reservation_app/services/firestore_service.dart';

void main() {
  group('FirestoreService Tests', () {
    late FakeFirebaseFirestore fakeFirestore;
    late FirestoreService service;

    setUp(() {
      fakeFirestore = FakeFirebaseFirestore();
      service = FirestoreService(firestore: fakeFirestore);
    });

    test('adds a new service successfully', () async {
      final newService = ServiceModel(
        id: '',
        title: 'Swimming Pool',
        description: 'Enjoy the swimming pool',
        icon: 'pool',
      );

      await service.addService(newService);

      final result = await fakeFirestore.collection('services').get();

      expect(result.docs.length, 1);
      expect(result.docs.first.data()['title'], 'Swimming Pool');
    });

    test('reads services successfully', () async {
      await fakeFirestore.collection('services').add({
        'title': 'Laundry',
        'description': 'Laundry service',
        'icon': 'laundry',
      });

      final result = await service.getServices().first;

      expect(result.length, 1);
      expect(result.first.title, 'Laundry');
    });

    test('updates an existing service successfully', () async {
      final document = await fakeFirestore.collection('services').add({
        'title': 'Laundry',
        'description': 'Old description',
        'icon': 'laundry',
      });

      final updatedService = ServiceModel(
        id: document.id,
        title: 'Laundry',
        description: 'Updated description',
        icon: 'laundry',
      );

      await service.updateService(updatedService);

      final result = await fakeFirestore
          .collection('services')
          .doc(document.id)
          .get();

      expect(result.data()?['description'], 'Updated description');
    });

    test('deletes an existing service successfully', () async {
      final document = await fakeFirestore.collection('services').add({
        'title': 'Laundry',
        'description': 'Laundry service',
        'icon': 'laundry',
      });

      await service.deleteService(document.id);

      final result = await fakeFirestore.collection('services').get();

      expect(result.docs, isEmpty);
    });
  });
}
