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
    // Try multiple common service types that ESP32 might advertise
    final serviceTypes = ['_arduino._tcp', '_http._tcp', '_mqtt._tcp'];
    
    for (final type in serviceTypes) {
      final ip = await _discoverViaService(type, hostname);
      if (ip != null) return ip;
    }
    
    debugPrint('MdnsService: No IP resolved after trying multiple service types.');
    return null;
  }

  Future<String?> _discoverViaService(String serviceType, String targetHostname) async {
    _isScanning = true;
    notifyListeners();
    
    debugPrint('MdnsService: Browsing for $serviceType to find $targetHostname ...');
    
    Discovery? discovery;
    
    try {
      discovery = await startDiscovery(serviceType, ipLookupType: IpLookupType.any);
      
      String? resolvedIp;

      // Helper to process a found service
      void processService(Service service) {
        final host = service.host;
        final addresses = service.addresses;
        String? ip;
        
        if (addresses != null && addresses.isNotEmpty) {
          ip = addresses.first.address;
        }
        
        debugPrint('MdnsService: INFO - Discovered service:');
        debugPrint('  - Name: ${service.name}');
        debugPrint('  - Type: ${service.type}');
        debugPrint('  - Host: $host');
        debugPrint('  - IP: $ip');
        
        final lowerTarget = targetHostname.toLowerCase();
        final lowerHost = host?.toLowerCase() ?? '';
        final lowerName = service.name?.toLowerCase() ?? '';

        if (lowerHost.contains(lowerTarget) || lowerName.contains(lowerTarget)) {
          debugPrint('MdnsService: MATCH FOUND! -> $ip');
          resolvedIp = ip;
        }
      }

      // 1. Check services already found during bridge initialization
      for (final s in discovery.services) {
        processService(s);
        if (resolvedIp != null) break;
      }

      // 2. Define and add the listener for new services
      void serviceListener(Service service, ServiceStatus status) {
        if (status == ServiceStatus.found) {
          processService(service);
        }
      }

      // Add the listener
      discovery.addServiceListener(serviceListener);

      // Wait up to 2 seconds for discovery (ESPs usually respond fast)
      await Future.delayed(const Duration(seconds: 2));
      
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
