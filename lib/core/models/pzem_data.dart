/// Model representing PZEM-004T sensor data.
class PzemData {
  final double voltage;
  final double current;
  final double power;
  final double energy;
  final DateTime timestamp;

  const PzemData({
    required this.voltage,
    required this.current,
    required this.power,
    required this.energy,
    required this.timestamp,
  });

  factory PzemData.fromJson(Map<String, dynamic> json) {
    return PzemData(
      voltage: (json['voltage'] ?? 0.0).toDouble(),
      current: (json['current'] ?? 0.0).toDouble(),
      power: (json['power'] ?? 0.0).toDouble(),
      energy: (json['energy'] ?? 0.0).toDouble(),
      timestamp: DateTime.now(),
    );
  }

  factory PzemData.empty() {
    return PzemData(
      voltage: 0.0,
      current: 0.0,
      power: 0.0,
      energy: 0.0,
      timestamp: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'voltage': voltage,
      'current': current,
      'power': power,
      'energy': energy,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
