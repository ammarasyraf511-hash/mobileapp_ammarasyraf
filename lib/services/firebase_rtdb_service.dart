import 'dart:async';

import 'package:firebase_database/firebase_database.dart';

class DeviceSnapshot {
  const DeviceSnapshot({
    required this.temperature,
    required this.humidity,
    required this.ledOn,
    required this.buzzerOn,
    required this.lastUpdated,
  });

  final double? temperature;
  final double? humidity;
  final bool? ledOn;
  final bool? buzzerOn;
  final DateTime? lastUpdated;

  bool get hasReadings => temperature != null && humidity != null;
}

class FirebaseRtdbService {
  FirebaseRtdbService({FirebaseDatabase? database})
    : _database = database ?? FirebaseDatabase.instance;

  final FirebaseDatabase _database;

  DatabaseReference get _root => _database.ref();

  Stream<DeviceSnapshot> deviceStream() {
    return _root.onValue.map(_mapEventToSnapshot);
  }

  Future<void> setLed(bool value) async {
    await _root.child('status/led').set(value);
  }

  Future<void> setBuzzer(bool value) async {
    await _root.child('status/buzzer').set(value);
  }

  DeviceSnapshot _mapEventToSnapshot(DatabaseEvent event) {
    final data = event.snapshot.value;

    if (data is! Map) {
      return const DeviceSnapshot(
        temperature: null,
        humidity: null,
        ledOn: null,
        buzzerOn: null,
        lastUpdated: null,
      );
    }

    final root = Map<Object?, Object?>.from(data);
    final dataNode = root['data'] is Map
        ? Map<Object?, Object?>.from(root['data'] as Map)
        : <Object?, Object?>{};
    final statusNode = root['status'] is Map
        ? Map<Object?, Object?>.from(root['status'] as Map)
        : <Object?, Object?>{};

    final temp = _asDouble(dataNode['temperature']);
    final hum = _asDouble(dataNode['humidity']);
    final led = _asBool(statusNode['led']);
    final buzzer = _asBool(statusNode['buzzer']);

    // Try to read a timestamp if the RTDB node provides one
    final updatedMillis = dataNode['updatedAt'] ?? statusNode['updatedAt'];
    final updatedAt = updatedMillis is int
        ? DateTime.fromMillisecondsSinceEpoch(updatedMillis)
        : null;

    return DeviceSnapshot(
      temperature: temp,
      humidity: hum,
      ledOn: led,
      buzzerOn: buzzer,
      lastUpdated: updatedAt,
    );
  }

  double? _asDouble(dynamic value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  bool? _asBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      if (value.toLowerCase() == 'true') return true;
      if (value.toLowerCase() == 'false') return false;
    }
    return null;
  }
}
