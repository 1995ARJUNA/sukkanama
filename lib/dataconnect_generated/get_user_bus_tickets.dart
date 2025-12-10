part of 'generated.dart';

class GetUserBusTicketsVariablesBuilder {
  
  final FirebaseDataConnect _dataConnect;
  GetUserBusTicketsVariablesBuilder(this._dataConnect, );
  Deserializer<GetUserBusTicketsData> dataDeserializer = (dynamic json)  => GetUserBusTicketsData.fromJson(jsonDecode(json));
  
  Future<QueryResult<GetUserBusTicketsData, void>> execute() {
    return ref().execute();
  }

  QueryRef<GetUserBusTicketsData, void> ref() {
    
    return _dataConnect.query("GetUserBusTickets", dataDeserializer, emptySerializer, null);
  }
}

@immutable
class GetUserBusTicketsBusTickets {
  final String id;
  final GetUserBusTicketsBusTicketsBusSchedule busSchedule;
  final int seatNumber;
  final double pricePaid;
  GetUserBusTicketsBusTickets.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  busSchedule = GetUserBusTicketsBusTicketsBusSchedule.fromJson(json['busSchedule']),
  seatNumber = nativeFromJson<int>(json['seatNumber']),
  pricePaid = nativeFromJson<double>(json['pricePaid']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetUserBusTicketsBusTickets otherTyped = other as GetUserBusTicketsBusTickets;
    return id == otherTyped.id && 
    busSchedule == otherTyped.busSchedule && 
    seatNumber == otherTyped.seatNumber && 
    pricePaid == otherTyped.pricePaid;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, busSchedule.hashCode, seatNumber.hashCode, pricePaid.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    json['busSchedule'] = busSchedule.toJson();
    json['seatNumber'] = nativeToJson<int>(seatNumber);
    json['pricePaid'] = nativeToJson<double>(pricePaid);
    return json;
  }

  GetUserBusTicketsBusTickets({
    required this.id,
    required this.busSchedule,
    required this.seatNumber,
    required this.pricePaid,
  });
}

@immutable
class GetUserBusTicketsBusTicketsBusSchedule {
  final Timestamp departureTime;
  final Timestamp arrivalTime;
  final GetUserBusTicketsBusTicketsBusScheduleBusRoute busRoute;
  GetUserBusTicketsBusTicketsBusSchedule.fromJson(dynamic json):
  
  departureTime = Timestamp.fromJson(json['departureTime']),
  arrivalTime = Timestamp.fromJson(json['arrivalTime']),
  busRoute = GetUserBusTicketsBusTicketsBusScheduleBusRoute.fromJson(json['busRoute']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetUserBusTicketsBusTicketsBusSchedule otherTyped = other as GetUserBusTicketsBusTicketsBusSchedule;
    return departureTime == otherTyped.departureTime && 
    arrivalTime == otherTyped.arrivalTime && 
    busRoute == otherTyped.busRoute;
    
  }
  @override
  int get hashCode => Object.hashAll([departureTime.hashCode, arrivalTime.hashCode, busRoute.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['departureTime'] = departureTime.toJson();
    json['arrivalTime'] = arrivalTime.toJson();
    json['busRoute'] = busRoute.toJson();
    return json;
  }

  GetUserBusTicketsBusTicketsBusSchedule({
    required this.departureTime,
    required this.arrivalTime,
    required this.busRoute,
  });
}

@immutable
class GetUserBusTicketsBusTicketsBusScheduleBusRoute {
  final String origin;
  final String destination;
  GetUserBusTicketsBusTicketsBusScheduleBusRoute.fromJson(dynamic json):
  
  origin = nativeFromJson<String>(json['origin']),
  destination = nativeFromJson<String>(json['destination']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetUserBusTicketsBusTicketsBusScheduleBusRoute otherTyped = other as GetUserBusTicketsBusTicketsBusScheduleBusRoute;
    return origin == otherTyped.origin && 
    destination == otherTyped.destination;
    
  }
  @override
  int get hashCode => Object.hashAll([origin.hashCode, destination.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['origin'] = nativeToJson<String>(origin);
    json['destination'] = nativeToJson<String>(destination);
    return json;
  }

  GetUserBusTicketsBusTicketsBusScheduleBusRoute({
    required this.origin,
    required this.destination,
  });
}

@immutable
class GetUserBusTicketsData {
  final List<GetUserBusTicketsBusTickets> busTickets;
  GetUserBusTicketsData.fromJson(dynamic json):
  
  busTickets = (json['busTickets'] as List<dynamic>)
        .map((e) => GetUserBusTicketsBusTickets.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetUserBusTicketsData otherTyped = other as GetUserBusTicketsData;
    return busTickets == otherTyped.busTickets;
    
  }
  @override
  int get hashCode => busTickets.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['busTickets'] = busTickets.map((e) => e.toJson()).toList();
    return json;
  }

  GetUserBusTicketsData({
    required this.busTickets,
  });
}

