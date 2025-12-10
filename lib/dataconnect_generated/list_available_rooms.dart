part of 'generated.dart';

class ListAvailableRoomsVariablesBuilder {
  int capacity;
  DateTime checkInDate;
  DateTime checkOutDate;

  final FirebaseDataConnect _dataConnect;
  ListAvailableRoomsVariablesBuilder(this._dataConnect, {required  this.capacity,required  this.checkInDate,required  this.checkOutDate,});
  Deserializer<ListAvailableRoomsData> dataDeserializer = (dynamic json)  => ListAvailableRoomsData.fromJson(jsonDecode(json));
  Serializer<ListAvailableRoomsVariables> varsSerializer = (ListAvailableRoomsVariables vars) => jsonEncode(vars.toJson());
  Future<QueryResult<ListAvailableRoomsData, ListAvailableRoomsVariables>> execute() {
    return ref().execute();
  }

  QueryRef<ListAvailableRoomsData, ListAvailableRoomsVariables> ref() {
    ListAvailableRoomsVariables vars= ListAvailableRoomsVariables(capacity: capacity,checkInDate: checkInDate,checkOutDate: checkOutDate,);
    return _dataConnect.query("ListAvailableRooms", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class ListAvailableRoomsRooms {
  final String id;
  final String name;
  final String description;
  final int capacity;
  final double pricePerNight;
  final List<String>? amenities;
  final List<ListAvailableRoomsRoomsRoomBookingsOnRoom> roomBookings_on_room;
  ListAvailableRoomsRooms.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  name = nativeFromJson<String>(json['name']),
  description = nativeFromJson<String>(json['description']),
  capacity = nativeFromJson<int>(json['capacity']),
  pricePerNight = nativeFromJson<double>(json['pricePerNight']),
  amenities = json['amenities'] == null ? null : (json['amenities'] as List<dynamic>)
        .map((e) => nativeFromJson<String>(e))
        .toList(),
  roomBookings_on_room = (json['roomBookings_on_room'] as List<dynamic>)
        .map((e) => ListAvailableRoomsRoomsRoomBookingsOnRoom.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListAvailableRoomsRooms otherTyped = other as ListAvailableRoomsRooms;
    return id == otherTyped.id && 
    name == otherTyped.name && 
    description == otherTyped.description && 
    capacity == otherTyped.capacity && 
    pricePerNight == otherTyped.pricePerNight && 
    amenities == otherTyped.amenities && 
    roomBookings_on_room == otherTyped.roomBookings_on_room;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, name.hashCode, description.hashCode, capacity.hashCode, pricePerNight.hashCode, amenities.hashCode, roomBookings_on_room.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    json['name'] = nativeToJson<String>(name);
    json['description'] = nativeToJson<String>(description);
    json['capacity'] = nativeToJson<int>(capacity);
    json['pricePerNight'] = nativeToJson<double>(pricePerNight);
    if (amenities != null) {
      json['amenities'] = amenities?.map((e) => nativeToJson<String>(e)).toList();
    }
    json['roomBookings_on_room'] = roomBookings_on_room.map((e) => e.toJson()).toList();
    return json;
  }

  ListAvailableRoomsRooms({
    required this.id,
    required this.name,
    required this.description,
    required this.capacity,
    required this.pricePerNight,
    this.amenities,
    required this.roomBookings_on_room,
  });
}

@immutable
class ListAvailableRoomsRoomsRoomBookingsOnRoom {
  final String id;
  ListAvailableRoomsRoomsRoomBookingsOnRoom.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListAvailableRoomsRoomsRoomBookingsOnRoom otherTyped = other as ListAvailableRoomsRoomsRoomBookingsOnRoom;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  ListAvailableRoomsRoomsRoomBookingsOnRoom({
    required this.id,
  });
}

@immutable
class ListAvailableRoomsData {
  final List<ListAvailableRoomsRooms> rooms;
  ListAvailableRoomsData.fromJson(dynamic json):
  
  rooms = (json['rooms'] as List<dynamic>)
        .map((e) => ListAvailableRoomsRooms.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListAvailableRoomsData otherTyped = other as ListAvailableRoomsData;
    return rooms == otherTyped.rooms;
    
  }
  @override
  int get hashCode => rooms.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['rooms'] = rooms.map((e) => e.toJson()).toList();
    return json;
  }

  ListAvailableRoomsData({
    required this.rooms,
  });
}

@immutable
class ListAvailableRoomsVariables {
  final int capacity;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  ListAvailableRoomsVariables.fromJson(Map<String, dynamic> json):
  
  capacity = nativeFromJson<int>(json['capacity']),
  checkInDate = nativeFromJson<DateTime>(json['checkInDate']),
  checkOutDate = nativeFromJson<DateTime>(json['checkOutDate']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListAvailableRoomsVariables otherTyped = other as ListAvailableRoomsVariables;
    return capacity == otherTyped.capacity && 
    checkInDate == otherTyped.checkInDate && 
    checkOutDate == otherTyped.checkOutDate;
    
  }
  @override
  int get hashCode => Object.hashAll([capacity.hashCode, checkInDate.hashCode, checkOutDate.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['capacity'] = nativeToJson<int>(capacity);
    json['checkInDate'] = nativeToJson<DateTime>(checkInDate);
    json['checkOutDate'] = nativeToJson<DateTime>(checkOutDate);
    return json;
  }

  ListAvailableRoomsVariables({
    required this.capacity,
    required this.checkInDate,
    required this.checkOutDate,
  });
}

