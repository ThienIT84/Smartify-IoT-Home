/// Global constants used throughout the app (colors, URLs, keys, etc.)
///
/// Keep this file small and focused on values that truly are constant.
class AppConstants {
  AppConstants._();

  /// MQTT broker hostname for mDNS resolution.
  static const String mqttBrokerHostname = 'thanhthien';

  /// MQTT broker address used as fallback (Emulator).
  static const String mqttBrokerAddress = '10.0.2.2';

  /// MQTT broker static IP for real-device fallback.
  static const String mqttBrokerStaticIp = '10.169.73.193';

  /// Environment variable keys used to load configuration.
  static const String supabaseUrlEnv = 'SUPABASE_URL';
  static const String supabaseAnonKeyEnv = 'SUPABASE_ANON_KEY';
}
