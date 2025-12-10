part of 'generated.dart';

class CreateBusRouteVariablesBuilder {
  String destination;
  String estimatedDuration;
  String origin;
  Optional<String> _operatorName = Optional.optional(nativeFromJson, nativeToJson);

  final FirebaseDataConnect _dataConnect;  CreateBusRouteVariablesBuilder operatorName(String? t) {
   _operatorName.value = t;
   return this;
  }

  CreateBusRouteVariablesBuilder(this._dataConnect, {required  this.destination,required  this.estimatedDuration,required  this.origin,});
  Deserializer<CreateBusRouteData> dataDeserializer = (dynamic json)  => CreateBusRouteData.fromJson(jsonDecode(json));
  Serializer<CreateBusRouteVariables> varsSerializer = (CreateBusRouteVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<CreateBusRouteData, CreateBusRouteVariables>> execute() {
    return ref().execute();
  }

  MutationRef<CreateBusRouteData, CreateBusRouteVariables> ref() {
    CreateBusRouteVariables vars= CreateBusRouteVariables(destination: destination,estimatedDuration: estimatedDuration,origin: origin,operatorName: _operatorName,);
    return _dataConnect.mutation("CreateBusRoute", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class CreateBusRouteBusRouteInsert {
  final String id;
  CreateBusRouteBusRouteInsert.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateBusRouteBusRouteInsert otherTyped = other as CreateBusRouteBusRouteInsert;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  CreateBusRouteBusRouteInsert({
    required this.id,
  });
}

@immutable
class CreateBusRouteData {
  final CreateBusRouteBusRouteInsert busRoute_insert;
  CreateBusRouteData.fromJson(dynamic json):
  
  busRoute_insert = CreateBusRouteBusRouteInsert.fromJson(json['busRoute_insert']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateBusRouteData otherTyped = other as CreateBusRouteData;
    return busRoute_insert == otherTyped.busRoute_insert;
    
  }
  @override
  int get hashCode => busRoute_insert.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['busRoute_insert'] = busRoute_insert.toJson();
    return json;
  }

  CreateBusRouteData({
    required this.busRoute_insert,
  });
}

@immutable
class CreateBusRouteVariables {
  final String destination;
  final String estimatedDuration;
  final String origin;
  late final Optional<String>operatorName;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  CreateBusRouteVariables.fromJson(Map<String, dynamic> json):
  
  destination = nativeFromJson<String>(json['destination']),
  estimatedDuration = nativeFromJson<String>(json['estimatedDuration']),
  origin = nativeFromJson<String>(json['origin']) {
  
  
  
  
  
    operatorName = Optional.optional(nativeFromJson, nativeToJson);
    operatorName.value = json['operatorName'] == null ? null : nativeFromJson<String>(json['operatorName']);
  
  }
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateBusRouteVariables otherTyped = other as CreateBusRouteVariables;
    return destination == otherTyped.destination && 
    estimatedDuration == otherTyped.estimatedDuration && 
    origin == otherTyped.origin && 
    operatorName == otherTyped.operatorName;
    
  }
  @override
  int get hashCode => Object.hashAll([destination.hashCode, estimatedDuration.hashCode, origin.hashCode, operatorName.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['destination'] = nativeToJson<String>(destination);
    json['estimatedDuration'] = nativeToJson<String>(estimatedDuration);
    json['origin'] = nativeToJson<String>(origin);
    if(operatorName.state == OptionalState.set) {
      json['operatorName'] = operatorName.toJson();
    }
    return json;
  }

  CreateBusRouteVariables({
    required this.destination,
    required this.estimatedDuration,
    required this.origin,
    required this.operatorName,
  });
}

