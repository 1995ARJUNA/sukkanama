class Establishment {
  final String id;
  final String name;
  final String address;
  final String ownerUid;
  final String type; // New: Establishment type
  final String regNo; // New: Registration Number
  final String? registrationDocUrl; // New: Registration Document URL
  final String verifiedStatus; // New: Verified Status
  final String googleLocationAddress; // New: Descriptive address from Google Maps
  final double? latitude; // New: Latitude for Google Maps location
  final double? longitude; // New: Longitude for Google Maps location
  final String province;
  final String district;
  final String nearestTown; // New: Nearest Town
  final String voiceNo; // New: Voice Number (mandatory)
  final String whatsappNo; // New: WhatsApp Number (mandatory)
  final String landlineNo; // New: Landline Number (mandatory)
  final String? email; // New: Email (optional)
  final List<String> images;

  // New fields
  final String bookingType; // 'day' or 'hourly'
  final String? dayBookingCheckinTime;
  final String? dayBookingCheckoutTime;
  final String? hourlyBookingStartTime;
  final String? hourlyBookingEndTime;
  final String? maintenanceTime;
  final bool canBookRoomsSeparately;
  final bool foodAndBeveragesAvailable;
  final String? menuCardUrl;
  final double extraHeadFee;
  final double bookingAdvancePercentage;
  final int bookingWindowDays; // This will be set based on subscription
  final int cancellationPolicyDays;
  final double cancellationRefundPercentage;
  final String? bookingRulesText;
  final String? bookingRulesUrl;
  final String? extraFacilities;
  final String? bankAccountNumber;
  final String? bankName;
  final String? bankBranch;
  final String approvalStatus;

  // View-specific fields
  int? availableRoomCount;

  Establishment({
    required this.id,
    required this.name,
    required this.address,
    required this.ownerUid,
    required this.type,
    required this.regNo,
    this.registrationDocUrl,
    this.verifiedStatus = 'non',
    required this.province,
    required this.district,
    required this.nearestTown,
    required this.voiceNo,
    required this.whatsappNo,
    required this.landlineNo,
    this.googleLocationAddress = '',
    this.latitude,
    this.longitude,
    this.email,
    required this.images,
    // New fields
    this.bookingType = 'day',
    this.dayBookingCheckinTime,
    this.dayBookingCheckoutTime,
    this.hourlyBookingStartTime,
    this.hourlyBookingEndTime,
    this.maintenanceTime,
    this.canBookRoomsSeparately = true,
    this.foodAndBeveragesAvailable = false,
    this.menuCardUrl,
    this.extraHeadFee = 0.0,
    this.bookingAdvancePercentage = 0.0,
    this.bookingWindowDays = 30, // Default to 30 for free trial
    this.cancellationPolicyDays = 0,
    this.cancellationRefundPercentage = 0.0,
    this.bookingRulesText,
    this.bookingRulesUrl,
    this.extraFacilities,
    this.bankAccountNumber,
    this.bankName,
    this.bankBranch,
    this.approvalStatus = 'pending',
    this.availableRoomCount,
  });

  factory Establishment.fromMap(Map<String, dynamic> map, String id) =>
      Establishment(
        id: id,
        name: map['name'] ?? '',
        address: map['address'] ?? '',
        ownerUid: map['ownerUid'] ?? '',
        type: map['type'] ?? '', // New
        regNo: map['regNo'] ?? '', // New
        registrationDocUrl: map['registrationDocUrl'], // New
        verifiedStatus: map['verifiedStatus'] ?? 'non', // New
        googleLocationAddress: map['googleLocationAddress'] ?? '', // New
        latitude: (map['latitude'] as num?)?.toDouble(), // New
        longitude: (map['longitude'] as num?)?.toDouble(), // New
        province: map['province'] ?? '',
        district: map['district'] ?? '',
        nearestTown: map['nearestTown'] ?? '', // New
        voiceNo: map['voiceNo'] ?? '', // New
        whatsappNo: map['whatsappNo'] ?? '', // New
        landlineNo: map['landlineNo'] ?? '', // New
        email: map['email'], // New
        images: List<String>.from(map['images'] ?? []),
        bookingType: map['bookingType'] ?? 'day',
        dayBookingCheckinTime: map['dayBookingCheckinTime'],
        dayBookingCheckoutTime: map['dayBookingCheckoutTime'],
        hourlyBookingStartTime: map['hourlyBookingStartTime'],
        hourlyBookingEndTime: map['hourlyBookingEndTime'],
        maintenanceTime: map['maintenanceTime'],
        canBookRoomsSeparately: map['canBookRoomsSeparately'] ?? true,
        foodAndBeveragesAvailable: map['foodAndBeveragesAvailable'] ?? false,
        menuCardUrl: map['menuCardUrl'],
        extraHeadFee: (map['extraHeadFee'] as num?)?.toDouble() ?? 0.0,
        bookingAdvancePercentage: (map['bookingAdvancePercentage'] as num?)?.toDouble() ?? 0.0,
        bookingWindowDays: map['bookingWindowDays'] ?? 30,
        cancellationPolicyDays: map['cancellationPolicyDays'] ?? 0,
        cancellationRefundPercentage: (map['cancellationRefundPercentage'] as num?)?.toDouble() ?? 0.0,
        bookingRulesText: map['bookingRulesText'],
        bookingRulesUrl: map['bookingRulesUrl'],
        extraFacilities: map['extraFacilities'],
        bankAccountNumber: map['bankAccountNumber'],
        bankName: map['bankName'],
        bankBranch: map['bankBranch'],
        approvalStatus: map['approvalStatus'] ?? 'pending',
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'address': address,
        'ownerUid': ownerUid,
        'type': type, // New
        'regNo': regNo, // New
        'registrationDocUrl': registrationDocUrl, // New
        'verifiedStatus': verifiedStatus, // New
        'googleLocationAddress': googleLocationAddress, // New
        'latitude': latitude, // New
        'longitude': longitude, // New
        'province': province,
        'district': district,
        'nearestTown': nearestTown, // New
        'voiceNo': voiceNo, // New
        'whatsappNo': whatsappNo, // New
        'landlineNo': landlineNo, // New
        'email': email, // New
        'images': images,
        'bookingType': bookingType,
        'dayBookingCheckinTime': dayBookingCheckinTime,
        'dayBookingCheckoutTime': dayBookingCheckoutTime,
        'hourlyBookingStartTime': hourlyBookingStartTime,
        'hourlyBookingEndTime': hourlyBookingEndTime,
        'maintenanceTime': maintenanceTime,
        'canBookRoomsSeparately': canBookRoomsSeparately,
        'foodAndBeveragesAvailable': foodAndBeveragesAvailable,
        'menuCardUrl': menuCardUrl,
        'extraHeadFee': extraHeadFee,
        'bookingAdvancePercentage': bookingAdvancePercentage,
        'bookingWindowDays': bookingWindowDays,
        'cancellationPolicyDays': cancellationPolicyDays,
        'cancellationRefundPercentage': cancellationRefundPercentage,
        'bookingRulesText': bookingRulesText,
        'bookingRulesUrl': bookingRulesUrl,
        'extraFacilities': extraFacilities,
        'bankAccountNumber': bankAccountNumber,
        'bankName': bankName,
        'bankBranch': bankBranch,
        'approvalStatus': approvalStatus,
      };

  Establishment copyWith({
    String? id,
    String? name,
    String? address,
    String? ownerUid,
    String? type,
    String? regNo,
    String? registrationDocUrl,
    String? verifiedStatus,
    String? googleLocationAddress,
    double? latitude,
    double? longitude,
    String? province,
    String? district,
    String? nearestTown,
    String? voiceNo,
    String? whatsappNo,
    String? landlineNo,
    String? email,
    List<String>? images,
    String? bookingType,
    String? dayBookingCheckinTime,
    String? dayBookingCheckoutTime,
    String? hourlyBookingStartTime,
    String? hourlyBookingEndTime,
    String? maintenanceTime,
    bool? canBookRoomsSeparately,
    bool? foodAndBeveragesAvailable,
    String? menuCardUrl,
    double? extraHeadFee,
    double? bookingAdvancePercentage,
    int? bookingWindowDays,
    int? cancellationPolicyDays,
    double? cancellationRefundPercentage,
    String? bookingRulesText,
    String? bookingRulesUrl,
    String? extraFacilities,
    String? bankAccountNumber,
    String? bankName,
    String? bankBranch,
    String? approvalStatus,
    int? availableRoomCount,
  }) {
    return Establishment(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      ownerUid: ownerUid ?? this.ownerUid,
      type: type ?? this.type,
      regNo: regNo ?? this.regNo,
      registrationDocUrl: registrationDocUrl ?? this.registrationDocUrl,
      verifiedStatus: verifiedStatus ?? this.verifiedStatus,
      googleLocationAddress:
          googleLocationAddress ?? this.googleLocationAddress,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      province: province ?? this.province,
      district: district ?? this.district,
      nearestTown: nearestTown ?? this.nearestTown,
      voiceNo: voiceNo ?? this.voiceNo,
      whatsappNo: whatsappNo ?? this.whatsappNo,
      landlineNo: landlineNo ?? this.landlineNo,
      email: email ?? this.email,
      images: images ?? this.images,
      bookingType: bookingType ?? this.bookingType,
      dayBookingCheckinTime:
          dayBookingCheckinTime ?? this.dayBookingCheckinTime,
      dayBookingCheckoutTime:
          dayBookingCheckoutTime ?? this.dayBookingCheckoutTime,
      hourlyBookingStartTime:
          hourlyBookingStartTime ?? this.hourlyBookingStartTime,
      hourlyBookingEndTime: hourlyBookingEndTime ?? this.hourlyBookingEndTime,
      maintenanceTime: maintenanceTime ?? this.maintenanceTime,
      canBookRoomsSeparately:
          canBookRoomsSeparately ?? this.canBookRoomsSeparately,
      foodAndBeveragesAvailable:
          foodAndBeveragesAvailable ?? this.foodAndBeveragesAvailable,
      menuCardUrl: menuCardUrl ?? this.menuCardUrl,
      extraHeadFee: extraHeadFee ?? this.extraHeadFee,
      bookingAdvancePercentage:
          bookingAdvancePercentage ?? this.bookingAdvancePercentage,
      bookingWindowDays: bookingWindowDays ?? this.bookingWindowDays,
      cancellationPolicyDays:
          cancellationPolicyDays ?? this.cancellationPolicyDays,
      cancellationRefundPercentage:
          cancellationRefundPercentage ?? this.cancellationRefundPercentage,
      bookingRulesText: bookingRulesText ?? this.bookingRulesText,
      bookingRulesUrl: bookingRulesUrl ?? this.bookingRulesUrl,
      extraFacilities: extraFacilities ?? this.extraFacilities,
      bankAccountNumber: bankAccountNumber ?? this.bankAccountNumber,
      bankName: bankName ?? this.bankName,
      bankBranch: bankBranch ?? this.bankBranch,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      availableRoomCount: availableRoomCount ?? this.availableRoomCount,
    );
  }
}
