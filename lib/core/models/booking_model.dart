import 'package:cloud_firestore/cloud_firestore.dart';

enum BookingStatus {
  pending,
  temporaryConfirm,
  confirmed,
  cancelled,
  checkedIn,
  checkedOut,
}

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

  // New fields for enhanced day booking
  final int? userElderCount;
  final int? userChildCount;
  final List<int>? childrenAges;
  final int? extraHeadCount;
  final double? extraHeadFee;
  final double? totalBookingAmount;
  final double? advanceAmount;
  final String? nearestCity;
  final String? district;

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
    // New fields
    this.userElderCount,
    this.userChildCount,
    this.childrenAges,
    this.extraHeadCount,
    this.extraHeadFee,
    this.totalBookingAmount,
    this.advanceAmount,
    this.nearestCity,
    this.district,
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
      // New fields for enhanced day booking
      'userElderCount': userElderCount,
      'userChildCount': userChildCount,
      'childrenAges': childrenAges,
      'extraHeadCount': extraHeadCount,
      'extraHeadFee': extraHeadFee,
      'totalBookingAmount': totalBookingAmount,
      'advanceAmount': advanceAmount,
      'nearestCity': nearestCity,
      'district': district,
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
      // New fields for enhanced day booking
      userElderCount: data['userElderCount'],
      userChildCount: data['userChildCount'],
      childrenAges: (data['childrenAges'] as List<dynamic>?)
          ?.map((age) => age as int)
          .toList(),
      extraHeadCount: data['extraHeadCount'],
      extraHeadFee: (data['extraHeadFee'] as num?)?.toDouble(),
      totalBookingAmount: (data['totalBookingAmount'] as num?)?.toDouble(),
      advanceAmount: (data['advanceAmount'] as num?)?.toDouble(),
      nearestCity: data['nearestCity'],
      district: data['district'],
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
    // New fields for enhanced day booking
    int? userElderCount,
    int? userChildCount,
    List<int>? childrenAges,
    int? extraHeadCount,
    double? extraHeadFee,
    double? totalBookingAmount,
    double? advanceAmount,
    String? nearestCity,
    String? district,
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
      // New fields for enhanced day booking
      userElderCount: userElderCount ?? this.userElderCount,
      userChildCount: userChildCount ?? this.userChildCount,
      childrenAges: childrenAges ?? this.childrenAges,
      extraHeadCount: extraHeadCount ?? this.extraHeadCount,
      extraHeadFee: extraHeadFee ?? this.extraHeadFee,
      totalBookingAmount: totalBookingAmount ?? this.totalBookingAmount,
      advanceAmount: advanceAmount ?? this.advanceAmount,
      nearestCity: nearestCity ?? this.nearestCity,
      district: district ?? this.district,
    );
  }
}
