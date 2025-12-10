# dataconnect_generated SDK

## Installation
```sh
flutter pub get firebase_data_connect
flutterfire configure
```
For more information, see [Flutter for Firebase installation documentation](https://firebase.google.com/docs/data-connect/flutter-sdk#use-core).

## Data Connect instance
Each connector creates a static class, with an instance of the `DataConnect` class that can be used to connect to your Data Connect backend and call operations.

### Connecting to the emulator

```dart
String host = 'localhost'; // or your host name
int port = 9399; // or your port number
ExampleConnector.instance.dataConnect.useDataConnectEmulator(host, port);
```

You can also call queries and mutations by using the connector class.
## Queries

### ListAvailableRooms
#### Required Arguments
```dart
int capacity = ...;
DateTime checkInDate = ...;
DateTime checkOutDate = ...;
ExampleConnector.instance.listAvailableRooms(
  capacity: capacity,
  checkInDate: checkInDate,
  checkOutDate: checkOutDate,
).execute();
```



#### Return Type
`execute()` returns a `QueryResult<ListAvailableRoomsData, ListAvailableRoomsVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

/// Result of a query request. Created to hold extra variables in the future.
class QueryResult<Data, Variables> extends OperationResult<Data, Variables> {
  QueryResult(super.dataConnect, super.data, super.ref);
}

final result = await ExampleConnector.instance.listAvailableRooms(
  capacity: capacity,
  checkInDate: checkInDate,
  checkOutDate: checkOutDate,
);
ListAvailableRoomsData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
int capacity = ...;
DateTime checkInDate = ...;
DateTime checkOutDate = ...;

final ref = ExampleConnector.instance.listAvailableRooms(
  capacity: capacity,
  checkInDate: checkInDate,
  checkOutDate: checkOutDate,
).ref();
ref.execute();

ref.subscribe(...);
```


### GetUserBusTickets
#### Required Arguments
```dart
// No required arguments
ExampleConnector.instance.getUserBusTickets().execute();
```



#### Return Type
`execute()` returns a `QueryResult<GetUserBusTicketsData, void>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

/// Result of a query request. Created to hold extra variables in the future.
class QueryResult<Data, Variables> extends OperationResult<Data, Variables> {
  QueryResult(super.dataConnect, super.data, super.ref);
}

final result = await ExampleConnector.instance.getUserBusTickets();
GetUserBusTicketsData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
final ref = ExampleConnector.instance.getUserBusTickets().ref();
ref.execute();

ref.subscribe(...);
```

## Mutations

### CreateBusRoute
#### Required Arguments
```dart
String destination = ...;
String estimatedDuration = ...;
String origin = ...;
ExampleConnector.instance.createBusRoute(
  destination: destination,
  estimatedDuration: estimatedDuration,
  origin: origin,
).execute();
```

#### Optional Arguments
We return a builder for each query. For CreateBusRoute, we created `CreateBusRouteBuilder`. For queries and mutations with optional parameters, we return a builder class.
The builder pattern allows Data Connect to distinguish between fields that haven't been set and fields that have been set to null. A field can be set by calling its respective setter method like below:
```dart
class CreateBusRouteVariablesBuilder {
  ...
   CreateBusRouteVariablesBuilder operatorName(String? t) {
   _operatorName.value = t;
   return this;
  }

  ...
}
ExampleConnector.instance.createBusRoute(
  destination: destination,
  estimatedDuration: estimatedDuration,
  origin: origin,
)
.operatorName(operatorName)
.execute();
```

#### Return Type
`execute()` returns a `OperationResult<CreateBusRouteData, CreateBusRouteVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await ExampleConnector.instance.createBusRoute(
  destination: destination,
  estimatedDuration: estimatedDuration,
  origin: origin,
);
CreateBusRouteData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String destination = ...;
String estimatedDuration = ...;
String origin = ...;

final ref = ExampleConnector.instance.createBusRoute(
  destination: destination,
  estimatedDuration: estimatedDuration,
  origin: origin,
).ref();
ref.execute();
```


### BookRoom
#### Required Arguments
```dart
String roomId = ...;
DateTime checkInDate = ...;
DateTime checkOutDate = ...;
double totalPrice = ...;
ExampleConnector.instance.bookRoom(
  roomId: roomId,
  checkInDate: checkInDate,
  checkOutDate: checkOutDate,
  totalPrice: totalPrice,
).execute();
```

#### Optional Arguments
We return a builder for each query. For BookRoom, we created `BookRoomBuilder`. For queries and mutations with optional parameters, we return a builder class.
The builder pattern allows Data Connect to distinguish between fields that haven't been set and fields that have been set to null. A field can be set by calling its respective setter method like below:
```dart
class BookRoomVariablesBuilder {
  ...
   BookRoomVariablesBuilder numberOfGuests(int? t) {
   _numberOfGuests.value = t;
   return this;
  }

  ...
}
ExampleConnector.instance.bookRoom(
  roomId: roomId,
  checkInDate: checkInDate,
  checkOutDate: checkOutDate,
  totalPrice: totalPrice,
)
.numberOfGuests(numberOfGuests)
.execute();
```

#### Return Type
`execute()` returns a `OperationResult<BookRoomData, BookRoomVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await ExampleConnector.instance.bookRoom(
  roomId: roomId,
  checkInDate: checkInDate,
  checkOutDate: checkOutDate,
  totalPrice: totalPrice,
);
BookRoomData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String roomId = ...;
DateTime checkInDate = ...;
DateTime checkOutDate = ...;
double totalPrice = ...;

final ref = ExampleConnector.instance.bookRoom(
  roomId: roomId,
  checkInDate: checkInDate,
  checkOutDate: checkOutDate,
  totalPrice: totalPrice,
).ref();
ref.execute();
```

