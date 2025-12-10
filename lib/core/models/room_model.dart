import 'package:cloud_firestore/cloud_firestore.dart';

class Room {
  final String id;
  final String establishmentId;
  final String name;
  final int elders;
  final int children;
  final int singleBeds;
  final int doubleBeds;
  final double price;
  final List<String> facilities;
  final String status;
  final String imageUrl;

  Room({
    required this.id,
    required this.establishmentId,
    required this.name,
    required this.elders,
    required this.children,
    required this.singleBeds,
    required this.doubleBeds,
    required this.price,
    required this.facilities,
    required this.status,
    required this.imageUrl,
  });

  factory Room.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Room(
      id: doc.id,
      establishmentId: data['establishmentId'] ?? '',
      name: data['name'] ?? '',
      elders: data['elders'] ?? 0,
      children: data['children'] ?? 0,
      singleBeds: data['singleBeds'] ?? 0,
      doubleBeds: data['doubleBeds'] ?? 0,
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      facilities: List<String>.from(data['facilities'] ?? []),
      status: data['status'] ?? 'available',
      imageUrl: data['imageUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'establishmentId': establishmentId,
      'name': name,
      'elders': elders,
      'children': children,
      'singleBeds': singleBeds,
      'doubleBeds': doubleBeds,
      'price': price,
      'facilities': facilities,
      'status': status,
      'imageUrl': imageUrl,
    };
  }
}
