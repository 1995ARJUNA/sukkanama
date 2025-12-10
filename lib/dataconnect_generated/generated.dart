library dataconnect_generated;
import 'package:firebase_data_connect/firebase_data_connect.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';

part 'create_bus_route.dart';

part 'list_available_rooms.dart';

part 'book_room.dart';

part 'get_user_bus_tickets.dart';







class ExampleConnector {
  
  
  CreateBusRouteVariablesBuilder createBusRoute ({required String destination, required String estimatedDuration, required String origin, }) {
    return CreateBusRouteVariablesBuilder(dataConnect, destination: destination,estimatedDuration: estimatedDuration,origin: origin,);
  }
  
  
  ListAvailableRoomsVariablesBuilder listAvailableRooms ({required int capacity, required DateTime checkInDate, required DateTime checkOutDate, }) {
    return ListAvailableRoomsVariablesBuilder(dataConnect, capacity: capacity,checkInDate: checkInDate,checkOutDate: checkOutDate,);
  }
  
  
  BookRoomVariablesBuilder bookRoom ({required String roomId, required DateTime checkInDate, required DateTime checkOutDate, required double totalPrice, }) {
    return BookRoomVariablesBuilder(dataConnect, roomId: roomId,checkInDate: checkInDate,checkOutDate: checkOutDate,totalPrice: totalPrice,);
  }
  
  
  GetUserBusTicketsVariablesBuilder getUserBusTickets () {
    return GetUserBusTicketsVariablesBuilder(dataConnect, );
  }
  

  static ConnectorConfig connectorConfig = ConnectorConfig(
    'us-east4',
    'example',
    'sukkanama',
  );

  ExampleConnector({required this.dataConnect});
  static ExampleConnector get instance {
    return ExampleConnector(
        dataConnect: FirebaseDataConnect.instanceFor(
            connectorConfig: connectorConfig,
            sdkType: CallerSDKType.generated));
  }

  FirebaseDataConnect dataConnect;
}
