part of 'generated.dart';

class BookRoomVariablesBuilder {
  String roomId;
  DateTime checkInDate;
  DateTime checkOutDate;
  Optional<int> _numberOfGuests = Optional.optional(nativeFromJson, nativeToJson);
  double totalPrice;

  final FirebaseDataConnect _dataConnect;  BookRoomVariablesBuilder numberOfGuests(int? t) {
   _numberOfGuests.value = t;
   return this;
  }

  BookRoomVariablesBuilder(this._dataConnect, {required  this.roomId,required  this.checkInDate,required  this.checkOutDate,required  this.totalPrice,});
  Deserializer<BookRoomData> dataDeserializer = (dynamic json)  => BookRoomData.fromJson(jsonDecode(json));
  Serializer<BookRoomVariables> varsSerializer = (BookRoomVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<BookRoomData, BookRoomVariables>> execute() {
    return ref().execute();
  }

  MutationRef<BookRoomData, BookRoomVariables> ref() {
    BookRoomVariables vars= BookRoomVariables(roomId: roomId,checkInDate: checkInDate,checkOutDate: checkOutDate,numberOfGuests: _numberOfGuests,totalPrice: totalPrice,);
    return _dataConnect.mutation("BookRoom", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class BookRoomRoomBookingInsert {
  final String id;
  BookRoomRoomBookingInsert.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final BookRoomRoomBookingInsert otherTyped = other as BookRoomRoomBookingInsert;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  BookRoomRoomBookingInsert({
    required this.id,
  });
}

@immutable
class BookRoomData {
  final BookRoomRoomBookingInsert roomBooking_insert;
  BookRoomData.fromJson(dynamic json):
  
  roomBooking_insert = BookRoomRoomBookingInsert.fromJson(json['roomBooking_insert']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final BookRoomData otherTyped = other as BookRoomData;
    return roomBooking_insert == otherTyped.roomBooking_insert;
    
  }
  @override
  int get hashCode => roomBooking_insert.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['roomBooking_insert'] = roomBooking_insert.toJson();
    return json;
  }

  BookRoomData({
    required this.roomBooking_insert,
  });
}

@immutable
class BookRoomVariables {
  final String roomId;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  late final Optional<int>numberOfGuests;
  final double totalPrice;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  BookRoomVariables.fromJson(Map<String, dynamic> json):
  
  roomId = nativeFromJson<String>(json['roomId']),
  checkInDate = nativeFromJson<DateTime>(json['checkInDate']),
  checkOutDate = nativeFromJson<DateTime>(json['checkOutDate']),
  totalPrice = nativeFromJson<double>(json['totalPrice']) {
  
  
  
  
  
    numberOfGuests = Optional.optional(nativeFromJson, nativeToJson);
    numberOfGuests.value = json['numberOfGuests'] == null ? null : nativeFromJson<int>(json['numberOfGuests']);
  
  
  }
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final BookRoomVariables otherTyped = other as BookRoomVariables;
    return roomId == otherTyped.roomId && 
    checkInDate == otherTyped.checkInDate && 
    checkOutDate == otherTyped.checkOutDate && 
    numberOfGuests == otherTyped.numberOfGuests && 
    totalPrice == otherTyped.totalPrice;
    
  }
  @override
  int get hashCode => Object.hashAll([roomId.hashCode, checkInDate.hashCode, checkOutDate.hashCode, numberOfGuests.hashCode, totalPrice.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['roomId'] = nativeToJson<String>(roomId);
    json['checkInDate'] = nativeToJson<DateTime>(checkInDate);
    json['checkOutDate'] = nativeToJson<DateTime>(checkOutDate);
    if(numberOfGuests.state == OptionalState.set) {
      json['numberOfGuests'] = numberOfGuests.toJson();
    }
    json['totalPrice'] = nativeToJson<double>(totalPrice);
    return json;
  }

  BookRoomVariables({
    required this.roomId,
    required this.checkInDate,
    required this.checkOutDate,
    required this.numberOfGuests,
    required this.totalPrice,
  });
}

