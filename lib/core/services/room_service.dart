import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/room_model.dart';

class RoomService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<Room>> getRoomsForEstablishment(String establishmentId) {
    return _db.collection('rooms')
        .where('establishmentId', isEqualTo: establishmentId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => Room.fromFirestore(doc)).toList());
  }

  Future<Room?> getRoomById(String roomId) async {
    final doc = await _db.collection('rooms').doc(roomId).get();
    if (doc.exists) {
      return Room.fromFirestore(doc);
    }
    return null;
  }
}
