import 'package:flutter/material.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'dart:async';
import 'dart:convert';
import '../core/models/pzem_data.dart';
import '../services/supabase_service.dart';

class MqttService {

  late MqttServerClient client;
  final ValueNotifier<bool> isConnected = ValueNotifier(false);
  final ValueNotifier<bool> relayState = ValueNotifier(false);
  final ValueNotifier<PzemData> pzemData = ValueNotifier(PzemData.empty());

  DateTime? _lastLoggedAt;

  // Default Topics
  final String cmdTopic = 'esp32c3/lamp/set';
  final String stateTopic = 'esp32c3/lamp/state';
  final String pzemTopic = 'esp32c3/pzem/data';
  final String resetTopic = 'esp32c3/prov_thien/reset';

  Future<void> connect(String server, {int port = 1883}) async {
    client = MqttServerClient(server, 'flutter_client_${DateTime.now().millisecondsSinceEpoch}');
    client.port = port;
    client.logging(on: false);
    client.keepAlivePeriod = 20;
    client.onDisconnected = _onDisconnected;
    client.onConnected = _onConnected;
    client.onSubscribed = _onSubscribed;
    client.pongCallback = _pong;

    try {
      await client.connect().timeout(
        const Duration(seconds: 3),
        onTimeout: () {
          debugPrint('MqttService: Connection timeout after 3s');
          client.disconnect();
          return null;
        },
      );
    } catch (e) {
      debugPrint('MQTT Exception: $e');
      client.disconnect();
    }

    if (client.connectionStatus!.state == MqttConnectionState.connected) {
      isConnected.value = true;
      _subscribeToTopics();
      _listenToMessages();
    } else {
      client.disconnect();
    }
  }

  void _subscribeToTopics() {
    client.subscribe(stateTopic, MqttQos.atLeastOnce);
    client.subscribe(pzemTopic, MqttQos.atLeastOnce);
  }

  void _listenToMessages() {
    client.updates!.listen((List<MqttReceivedMessage<MqttMessage?>>? c) {
      final recMess = c![0].payload as MqttPublishMessage;
      final pt = MqttPublishPayload.bytesToStringAsString(recMess.payload.message);
      final topic = c[0].topic;

      if (topic == stateTopic) {
        try {
          final data = jsonDecode(pt);
          relayState.value = data['relay'] == 'on';
        } catch (e) {
          // Fallback for raw string if JSON parsing fails
          relayState.value = pt == 'on' || pt == '1';
          debugPrint('Error parsing relay state JSON: $e');
        }
      } else if (topic == pzemTopic) {
        try {
          final data = jsonDecode(pt);
          final newData = PzemData.fromJson(data);
          pzemData.value = newData; // Update UI every 2s (real-time)

          // Log to Supabase every 20 seconds
          final now = DateTime.now();
          if (_lastLoggedAt == null || 
              now.difference(_lastLoggedAt!) >= const Duration(seconds: 20)) {
            SupabaseService.instance.logPowerMetric(newData.toJson());
            _lastLoggedAt = now;
            debugPrint('MqttService: Logged 20s interval power metric to Supabase');
          }
        } catch (e) {
          debugPrint('Error parsing PZEM data: $e');
        }
      }

    });
  }

  void toggleRelay(bool state) {
    if (client.connectionStatus?.state != MqttConnectionState.connected) {
      debugPrint('MQTT Client not connected: ${client.connectionStatus?.state}');
      return;
    }
    final builder = MqttClientPayloadBuilder();
    builder.addString(state ? 'on' : 'off');
    client.publishMessage(cmdTopic, MqttQos.exactlyOnce, builder.payload!);
  }

  void remoteReset() {
    if (client.connectionStatus?.state != MqttConnectionState.connected) {
      debugPrint('MQTT Client not connected, cannot reset');
      return;
    }
    final builder = MqttClientPayloadBuilder();
    builder.addString('reset');
    client.publishMessage(resetTopic, MqttQos.exactlyOnce, builder.payload!);
  }

  void _onConnected() {
    debugPrint('MQTT Client Connected');
  }

  void _onDisconnected() {
    debugPrint('MQTT Client Disconnected');
    isConnected.value = false;
  }

  void _onSubscribed(String topic) {
    debugPrint('Subscribed to topic: $topic');
  }

  void _pong() {
    debugPrint('Ping response received');
  }

  /// Subscribes to wildcard topics and collects unique device topics for [duration].
  /// Updated to match esp32c3 schema.
  Future<Set<String>> discoverDevices({
    Duration duration = const Duration(seconds: 10),
  }) async {
    if (!isConnected.value) return {};

    final discovered = <String>{};
    const wildcardState = 'esp32c3/+/state';
    const wildcardData = 'esp32c3/+/data';

    client.subscribe(wildcardState, MqttQos.atMostOnce);
    client.subscribe(wildcardData, MqttQos.atMostOnce);

    final sub = client.updates?.listen((messages) {
      for (final msg in messages) {
        final parts = msg.topic.split('/');
        // topic format: esp32c3/{device}/state|data
        if (parts.length == 3 && parts[0] == 'esp32c3') {
          discovered.add('${parts[0]}/${parts[1]}');
        }
      }
    });

    await Future.delayed(duration);
    sub?.cancel();

    // Unsubscribe wildcards after scan
    client.unsubscribe(wildcardState);
    client.unsubscribe(wildcardData);

    return discovered;
  }
}
