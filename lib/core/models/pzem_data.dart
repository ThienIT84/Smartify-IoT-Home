/// Model representing PZEM-004T sensor data.
class PzemData {
  final String deviceId;
  final double voltage;
  final double current;
  final double power;
  final double energy;
  final double frequency;
  final double powerFactor;
  final DateTime timestamp;

  const PzemData({
    required this.deviceId,
    required this.voltage,
    required this.current,
    required this.power,
    required this.energy,
    required this.frequency,
    required this.powerFactor,
    required this.timestamp,
  });

  factory PzemData.fromJson(Map<String, dynamic> json, {String? deviceId}) {
    return PzemData(
      deviceId: deviceId ?? json['device_id'] ?? '00000000-0000-0000-0000-000000000001',
      voltage: (json['voltage'] ?? 0.0).toDouble(),
      current: (json['current'] ?? 0.0).toDouble() / 1000.0,
      power: (json['power'] ?? 0.0).toDouble() / 1000.0,
      energy: (json['energy'] ?? 0.0).toDouble(),
      frequency: (json['frequency'] ?? 0.0).toDouble(),
      powerFactor: (json['pf'] ?? 0.0).toDouble(),

      timestamp: json['recorded_at'] != null 
          ? DateTime.parse(json['recorded_at']) 
          : DateTime.now(),
    );
  }



  factory PzemData.empty() {
    return PzemData(
      deviceId: '00000000-0000-0000-0000-000000000001',
      voltage: 0.0,
      current: 0.0,
      power: 0.0,
      energy: 0.0,
      frequency: 0.0,
      powerFactor: 0.0,
      timestamp: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'device_id': deviceId,
      'voltage': voltage,
      'current': current,
      'power': power,
      'energy': energy,
      // Removed 'frequency' and 'pf' as they are missing in the current DB schema
      'recorded_at': timestamp.toIso8601String(),
    };
  }
}


