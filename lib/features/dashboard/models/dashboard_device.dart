enum DashboardDeviceType { lamp, cctv, speaker, other }

class DashboardDevice {
  final String name;
  final String room;
  final String imagePath;
  final String protocol;
  final DashboardDeviceType type;
  final bool isOn;
  final bool livePreview;

  const DashboardDevice({
    required this.name,
    required this.room,
    required this.imagePath,
    required this.protocol,
    required this.type,
    required this.isOn,
    this.livePreview = false,
  });

  DashboardDevice copyWith({bool? isOn}) {
    return DashboardDevice(
      name: name,
      room: room,
      imagePath: imagePath,
      protocol: protocol,
      type: type,
      isOn: isOn ?? this.isOn,
      livePreview: livePreview,
    );
  }

  static DashboardDeviceType fromCategoryName(String categoryName) {
    switch (categoryName.toLowerCase()) {
      case 'lightning':
        return DashboardDeviceType.lamp;
      case 'cameras':
        return DashboardDeviceType.cctv;
      default:
        return DashboardDeviceType.other;
    }
  }
}
