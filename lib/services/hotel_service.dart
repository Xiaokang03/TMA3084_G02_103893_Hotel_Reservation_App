import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/hotel_model.dart';

class HotelService {
  final CollectionReference<Map<String, dynamic>> _hotels;

  HotelService({FirebaseFirestore? firestore})
    : _hotels = (firestore ?? FirebaseFirestore.instance).collection('hotels');

  Stream<List<HotelModel>> getHotels() {
    return _hotels.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return HotelModel.fromMap(doc.id, doc.data());
      }).toList();
    });
  }
}
