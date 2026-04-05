import 'package:flutter/foundation.dart';
import 'package:nsd/nsd.dart';
import 'dart:io';

/// Service to discover and resolve ESP32 devices on the local network via mDNS.
class MdnsService extends ChangeNotifier {
  bool _isScanning = false;
  bool get isScanning => _isScanning;

  /// Discovers the IP address for a given .local hostname.
  /// First tries via standard DNS lookup, then via mDNS service discovery if needed.
  Future<String?> resolveHostname(String hostname) async {
    final fullHostname = hostname.endsWith('.local') ? hostname : '$hostname.local';
    debugPrint('MdnsService: Resolving $fullHostname ...');

    try {
      // 1. Try direct lookup first (Many OSs handle .local via mDNS internally)
      final addresses = await InternetAddress.lookup(fullHostname).timeout(
        const Duration(seconds: 3),
      );
      if (addresses.isNotEmpty) {
        final ip = addresses.first.address;
        debugPrint('MdnsService: Resolved via lookup -> $ip');
        return ip;
      }
    } catch (e) {
      debugPrint('MdnsService: Direct lookup failed for $fullHostname: $e');
    }

    // 2. Fallback to Service Discovery if direct lookup fails
    // Note: This assumes the device advertises at least one service (_http._tcp or similar)
    return await _discoverViaService('_http._tcp', hostname);
  }

  Future<String?> _discoverViaService(String serviceType, String targetHostname) async {
    _isScanning = true;
    notifyListeners();
    
    debugPrint('MdnsService: Browsing for $serviceType to find $targetHostname ...');
    
    Discovery? discovery;
    
    try {
      discovery = await startDiscovery(serviceType, ipLookupType: IpLookupType.any);
      
      String? resolvedIp;
      
      // Define the listener as a named function so we can remove it later
      void serviceListener(Service service, ServiceStatus status) {
        if (status == ServiceStatus.found) {
          final host = service.host;
          final addresses = service.addresses;
          String? ip;
          
          if (addresses != null && addresses.isNotEmpty) {
            ip = addresses.first.address;
          }
          
          debugPrint('MdnsService: Discovered ${service.name} at $host ($ip)');
          
          if (host != null && (host.contains(targetHostname) || (service.name != null && service.name!.contains(targetHostname)))) {
            resolvedIp = ip;
          }
        }
      }

      // Add the listener
      discovery.addServiceListener(serviceListener);

      // Wait up to 5 seconds for discovery
      await Future.delayed(const Duration(seconds: 5));
      
      // Clean up: remove listener, then stop discovery
      discovery.removeServiceListener(serviceListener);
      await stopDiscovery(discovery);

      _isScanning = false;
      notifyListeners();
      return resolvedIp;
    } catch (e) {
      debugPrint('MdnsService: Discovery error: $e');
      // Try to stop discovery gracefully
      if (discovery != null) {
        try { await stopDiscovery(discovery); } catch (_) {}
      }
      _isScanning = false;
      notifyListeners();
      return null;
    }
  }
}
