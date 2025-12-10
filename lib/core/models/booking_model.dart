import 'package:cloud_firestore/cloud_firestore.dart';

enum BookingStatus { pending, temporaryConfirm, confirmed, cancelled, checkedIn, checkedOut }

extension BookingStatusExtension on BookingStatus {
  String toShortString() {
    return toString().split('.').last;
  }
}

BookingStatus bookingStatusFromString(String? status) {
  switch (status?.toLowerCase()) {
    case 'pending':
      return BookingStatus.pending;
    case 'temporaryconfirm':
      return BookingStatus.temporaryConfirm;
    case 'confirmed':
      return BookingStatus.confirmed;
    case 'cancelled':
      return BookingStatus.cancelled;
    case 'checkedin':
      return BookingStatus.checkedIn;
    case 'checkedout':
      return BookingStatus.checkedOut;
    default:
      return BookingStatus.pending;
  }
}

class BookingModel {
  final String id;
  final String userId;
  final String establishmentId;
  final String roomId;
  final String roomType;
  final DateTime startDate;
  final DateTime endDate;
  final BookingStatus bookingStatus;
  final double totalAmount;
  final DateTime createdAt;
  final String? ownerUid;
  final String? selectedTime;
  final int? numberOfDays;
  final String? ownerContact;
  final String? ownerWhatsapp;
  final String? qrCodeUrl;
  final String? paySlipUrl;
  final bool rulesAgreed;
  final DateTime? updatedAt;

  BookingModel({
    required this.id,
    required this.userId,
    required this.establishmentId,
    required this.roomId,
    required this.roomType,
    required this.startDate,
    required this.endDate,
    required this.bookingStatus,
    required this.totalAmount,
    required this.createdAt,
    this.ownerUid,
    this.selectedTime,
    this.numberOfDays,
    this.ownerContact,
    this.ownerWhatsapp,
    this.qrCodeUrl,
    this.paySlipUrl,
    this.rulesAgreed = false,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    final Map<String, dynamic> map = {
      'userId': userId,
      'establishmentId': establishmentId,
      'roomId': roomId,
      'roomType': roomType,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'bookingStatus': bookingStatus.toShortString(),
      'totalAmount': totalAmount,
      'createdAt': Timestamp.fromDate(createdAt),
      'rulesAgreed': rulesAgreed,
    };
    if (ownerUid != null) map['ownerUid'] = ownerUid;
    if (selectedTime != null) map['selectedTime'] = selectedTime;
    if (numberOfDays != null) map['numberOfDays'] = numberOfDays;
    if (ownerContact != null) map['ownerContact'] = ownerContact;
    if (ownerWhatsapp != null) map['ownerWhatsapp'] = ownerWhatsapp;
    if (qrCodeUrl != null) map['qrCodeUrl'] = qrCodeUrl;
    if (paySlipUrl != null) map['paySlipUrl'] = paySlipUrl;
    if (updatedAt != null) map['updatedAt'] = Timestamp.fromDate(updatedAt!);
    return map;
  }

  factory BookingModel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    DateTime parseTs(dynamic field) {
      if (field is Timestamp) return field.toDate();
      if (field is int) return DateTime.fromMillisecondsSinceEpoch(field);
      if (field is String) return DateTime.tryParse(field) ?? DateTime.now();
      return DateTime.now();
    }

    return BookingModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      establishmentId: data['establishmentId'] ?? '',
      roomId: data['roomId'] ?? '',
      roomType: data['roomType'] ?? '',
      startDate: parseTs(data['startDate']),
      endDate: parseTs(data['endDate']),
      bookingStatus: bookingStatusFromString(data['bookingStatus']),
      totalAmount: (data['totalAmount'] as num?)?.toDouble() ?? 0.0,
      createdAt: parseTs(data['createdAt']),
      ownerUid: data['ownerUid'],
      selectedTime: data['selectedTime'],
      numberOfDays: data['numberOfDays'],
      ownerContact: data['ownerContact'],
      ownerWhatsapp: data['ownerWhatsapp'],
      qrCodeUrl: data['qrCodeUrl'],
      paySlipUrl: data['paySlipUrl'],
      rulesAgreed: data['rulesAgreed'] ?? false,
      updatedAt: data['updatedAt'] != null ? parseTs(data['updatedAt']) : null,
    );
  }

  BookingModel copyWith({
    String? id,
    String? userId,
    String? establishmentId,
    String? roomId,
    String? roomType,
    DateTime? startDate,
    DateTime? endDate,
    BookingStatus? bookingStatus,
    double? totalAmount,
    DateTime? createdAt,
    String? ownerUid,
    String? selectedTime,
    int? numberOfDays,
    String? ownerContact,
    String? ownerWhatsapp,
    String? qrCodeUrl,
    String? paySlipUrl,
    bool? rulesAgreed,
    DateTime? updatedAt,
  }) {
    return BookingModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      establishmentId: establishmentId ?? this.establishmentId,
      roomId: roomId ?? this.roomId,
      roomType: roomType ?? this.roomType,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      bookingStatus: bookingStatus ?? this.bookingStatus,
      totalAmount: totalAmount ?? this.totalAmount,
      createdAt: createdAt ?? this.createdAt,
      ownerUid: ownerUid ?? this.ownerUid,
      selectedTime: selectedTime ?? this.selectedTime,
      numberOfDays: numberOfDays ?? this.numberOfDays,
      ownerContact: ownerContact ?? this.ownerContact,
      ownerWhatsapp: ownerWhatsapp ?? this.ownerWhatsapp,
      qrCodeUrl: qrCodeUrl ?? this.qrCodeUrl,
      paySlipUrl: paySlipUrl ?? this.paySlipUrl,
      rulesAgreed: rulesAgreed ?? this.rulesAgreed,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}