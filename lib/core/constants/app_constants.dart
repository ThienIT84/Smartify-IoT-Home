/// Global constants used throughout the app (colors, URLs, keys, etc.)
///
/// Keep this file small and focused on values that truly are constant.
class AppConstants {
  AppConstants._();

  /// MQTT broker hostname for mDNS resolution.
  static const String mqttBrokerHostname = 'thanhthien';

  /// MQTT broker address used as fallback.
  static const String mqttBrokerAddress = '10.0.2.2';

  /// Environment variable keys used to load configuration.
  static const String supabaseUrlEnv = 'SUPABASE_URL';
  static const String supabaseAnonKeyEnv = 'SUPABASE_ANON_KEY';
}
