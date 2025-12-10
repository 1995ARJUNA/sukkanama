import 'package:cloud_firestore/cloud_firestore.dart';

class ConnectionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create a connection request from an owner to a staff member
  Future<String> createRequest({
    required String targetUserUid,
    required String requesterUserUid,
    required String requesterName,
    required String requesterProfileId,
    required Map<String, dynamic> targetProfileData,
  }) async {
    final requestData = {
      'targetUserUid': targetUserUid,
      'requesterUserUid': requesterUserUid,
      'requesterName': requesterName,
      'requesterProfileId': requesterProfileId,
      'targetProfileData': targetProfileData,
      'status': 'pending', // pending, accepted, rejected
      'createdAt': FieldValue.serverTimestamp(),
    };
    final docRef = await _firestore.collection('connection_requests').add(requestData);
    return docRef.id;
  }

  // Get a stream of incoming requests for a staff member
  Stream<QuerySnapshot> getRequestsForUser(String targetUserUid) {
    return _firestore
        .collection('connection_requests')
        .where('targetUserUid', isEqualTo: targetUserUid)
        .where('status', isEqualTo: 'pending')
        .snapshots();
  }
  
  // Get a stream for a specific request, so the owner can listen for updates
  Stream<DocumentSnapshot> getRequestById(String requestId) {
    return _firestore.collection('connection_requests').doc(requestId).snapshots();
  }

  // Get a stream of requests initiated by an owner
  Stream<QuerySnapshot> getRequestsForOwner(String requesterUserUid) {
    return _firestore
        .collection('connection_requests')
        .where('requesterUserUid', isEqualTo: requesterUserUid)
        .where('status', whereIn: ['pending', 'rejected']) // Owner sees pending and rejected
        .snapshots();
  }

  // Update the status of a request
  Future<void> updateRequestStatus(String requestId, String status) async {
    await _firestore.collection('connection_requests').doc(requestId).update({
      'status': status,
    });
  }

  // Delete a request document (after it's handled)
  Future<void> deleteRequest(String requestId) async {
    await _firestore.collection('connection_requests').doc(requestId).delete();
  }
}
