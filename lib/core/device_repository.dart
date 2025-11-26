import 'package:firebase_database/firebase_database.dart';

/// ===========================================================================
///  DEVICE SNAPSHOT
/// ===========================================================================
class DeviceSnapshot {
  const DeviceSnapshot({
    required this.temperature,
    required this.humidity,
    required this.ledOn,
    required this.buzzerOn,
    required this.isLedManual,
    required this.isBuzzerManual,
    required this.lastUpdated,
  });

  final double? temperature;
  final double? humidity;
  final bool? ledOn;
  final bool? buzzerOn;
  final bool? isLedManual;
  final bool? isBuzzerManual;
  final DateTime? lastUpdated;

  bool get hasSensorData => temperature != null && humidity != null;
}

/// ===========================================================================
///  DEVICE REPOSITORY
/// ===========================================================================
class DeviceRepository {
  DeviceRepository({FirebaseDatabase? database})
      : _database = database ??
      FirebaseDatabase.instanceFor(
        app: FirebaseDatabase.instance.app,
        databaseURL:
        "https://assesstment-3-default-rtdb.asia-southeast1.firebasedatabase.app/",
      );

  final FirebaseDatabase _database;

  DatabaseReference get _root => _database.ref();

  /// LIVE STREAM – baca keseluruhan root
  Stream<DeviceSnapshot> deviceStream() {
    return _root.onValue.map(_mapEventToSnapshot).asBroadcastStream();
  }

  /// CONTROL: LED manual
  Future<void> setLed(bool value) async {
    await _root.child("control").update({
      "ledManual": value,
    });
  }

  /// CONTROL: Buzzer manual
  Future<void> setBuzzer(bool value) async {
    await _root.child("control").update({
      "buzzerManual": value,
    });
  }

  /// Threshold functions
  Future<double?> fetchThreshold() async {
    final snapshot = await _root.child('settings/tempThreshold').get();

    final value = snapshot.value;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  Future<void> setThreshold(double value) async {
    await _root.child('settings').update({
      'tempThreshold': value,
    });
  }

  /// =======================================================================
  /// MAP FIREBASE -> MODEL
  /// =======================================================================
  DeviceSnapshot _mapEventToSnapshot(DatabaseEvent event) {
    final data = event.snapshot.value;

    if (data is! Map) {
      return const DeviceSnapshot(
        temperature: null,
        humidity: null,
        ledOn: null,
        buzzerOn: null,
        isLedManual: null,
        isBuzzerManual: null,
        lastUpdated: null,
      );
    }

    final root = Map<String, dynamic>.from(data);

    final dataNode = root['data'] is Map
        ? Map<String, dynamic>.from(root['data'])
        : <String, dynamic>{};

    final statusNode = root['status'] is Map
        ? Map<String, dynamic>.from(root['status'])
        : <String, dynamic>{};

    final controlNode = root['control'] is Map
        ? Map<String, dynamic>.from(root['control'])
        : <String, dynamic>{};

    DateTime? updatedTime;
    final rawTime = root['updatedAt'];
    if (rawTime is int) {
      updatedTime = DateTime.fromMillisecondsSinceEpoch(rawTime);
    }

    return DeviceSnapshot(
      temperature: (dataNode['temperature'] is num)
          ? (dataNode['temperature'] as num).toDouble()
          : null,
      humidity: (dataNode['humidity'] is num)
          ? (dataNode['humidity'] as num).toDouble()
          : null,
      ledOn: statusNode['led'] as bool? ?? false,
      buzzerOn: statusNode['buzzer'] as bool? ?? false,
      isLedManual: controlNode['ledManual'] as bool? ?? false,
      isBuzzerManual: controlNode['buzzerManual'] as bool? ?? false,
      lastUpdated: updatedTime,
    );
  }
}
