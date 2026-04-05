import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'features/splash/screens/splash_screen.dart';
import 'services/mqtt_service.dart';
import 'services/ble_provisioning_service.dart';
import 'services/mdns_service.dart';
import 'features/device_setup/device_setup_provider.dart';
import 'features/dashboard/dashboard_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: ".env");
    final url = dotenv.env['SUPABASE_URL'];
    final anonKey = dotenv.env['SUPABASE_ANON_KEY'];

    if (url != null && anonKey != null && url.isNotEmpty && anonKey.isNotEmpty) {
      await Supabase.initialize(url: url, anonKey: anonKey);
    } else {
      debugPrint('Supabase credentials are missing in .env');
    }
  } catch (e) {
    debugPrint("Setup Error: $e");
  }

  // Initialize services
  final mqttService = DashboardProvider.instance.mqttService;
  final bleService = BleProvisioningService();
  final mdnsService = MdnsService();

  runApp(
    MultiProvider(
      providers: [
        Provider<MqttService>.value(value: mqttService),
        ChangeNotifierProvider<BleProvisioningService>.value(value: bleService),
        ChangeNotifierProvider<MdnsService>.value(value: mdnsService),
        ChangeNotifierProvider<DeviceSetupProvider>(
          create: (_) => DeviceSetupProvider(
            mqttService: mqttService,
            bleService: bleService,
            mdnsService: mdnsService,
          ),
        ),
      ],
      child: const SmartHomeApp(),
    ),
  );
}

class SmartHomeApp extends StatelessWidget {
  const SmartHomeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smartify',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      builder: (context, child) {
        return SafeArea(
          top: true,
          bottom: false,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const SplashScreen(),
    );
  }
}
