/// Model representing an AI-generated alert.
class AiAlert {
  final String id;
  final String deviceId;
  final String alertType;
  final String message;
  final bool isResolved;
  final DateTime createdAt;

  const AiAlert({
    required this.id,
    required this.deviceId,
    required this.alertType,
    required this.message,
    required this.isResolved,
    required this.createdAt,
  });

  factory AiAlert.fromJson(Map<String, dynamic> json) {
    return AiAlert(
      id: json['id'] as String,
      deviceId: json['device_id'] as String,
      alertType: json['alert_type'] as String,
      message: json['message'] as String,
      isResolved: json['is_resolved'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'device_id': deviceId,
      'alert_type': alertType,
      'message': message,
      'is_resolved': isResolved,
      'created_at': createdAt.toIso8601String(),
    };
  }

  bool get isOverload => alertType == 'OVERLOAD';
  bool get isAnomaly => alertType == 'ANOMALY';
}
