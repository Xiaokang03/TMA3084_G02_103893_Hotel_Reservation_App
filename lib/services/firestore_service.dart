import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/service_model.dart';

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
    : _services = (firestore ?? FirebaseFirestore.instance).collection(
        'services',
      );

  final CollectionReference<Map<String, dynamic>> _services;

  Future<void> addService(ServiceModel service) async {
    await _services.add(service.toMap());
  }

  Stream<List<ServiceModel>> getServices() {
    return _services.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return ServiceModel.fromMap(doc.id, doc.data());
      }).toList();
    });
  }

  Future<void> updateService(ServiceModel service) async {
    await _services.doc(service.id).update(service.toMap());
  }

  Future<void> deleteService(String id) async {
    await _services.doc(id).delete();
  }
}
