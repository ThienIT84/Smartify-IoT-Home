/// Model representing a smart home device.
class Device {
  final String id;
  final String deviceCode;
  final String name;
  final String? location;
  final bool aiAlertEnabled;
  final String userId;
  final DateTime createdAt;

  const Device({
    required this.id,
    required this.deviceCode,
    required this.name,
    this.location,
    required this.aiAlertEnabled,
    required this.userId,
    required this.createdAt,
  });

  factory Device.fromJson(Map<String, dynamic> json) {
    return Device(
      id: json['id'] as String,
      deviceCode: json['device_code'] as String,
      name: json['name'] as String,
      location: json['location'] as String?,
      aiAlertEnabled: json['ai_alert_enabled'] as bool? ?? true,
      userId: json['user_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'device_code': deviceCode,
      'name': name,
      'location': location,
      'ai_alert_enabled': aiAlertEnabled,
      'user_id': userId,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
