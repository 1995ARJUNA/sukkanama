import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String? displayName;
  final String? photoURL;
  final String? authProvider;
  final Map<String, bool> roles;
  final bool emailVerified;
  final Map<String, dynamic> createdAt;

  UserModel({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoURL,
    this.authProvider,
    required this.roles,
    required this.emailVerified,
    required this.createdAt,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    
    // Handle createdAt for backward compatibility
    Map<String, dynamic> createdAtData;
    if (data['createdAt'] is Timestamp) {
      // If it's a Timestamp, convert it to a map with a default app name
      createdAtData = {'Sukkanama': data['createdAt']};
    } else if (data['createdAt'] is Map) {
      createdAtData = Map<String, dynamic>.from(data['createdAt']);
    } else {
      createdAtData = {};
    }

    return UserModel(
      uid: doc.id,
      email: data['email'] ?? '',
      displayName: data['displayName'],
      photoURL: data['photoURL'],
      authProvider: data['authProvider'],
      roles: Map<String, bool>.from(data['roles'] ?? {}),
      emailVerified: data['emailVerified'] ?? false,
      createdAt: createdAtData,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'photoURL': photoURL,
      'authProvider': authProvider,
      'roles': roles,
      'emailVerified': emailVerified,
      'createdAt': createdAt,
    };
  }
}