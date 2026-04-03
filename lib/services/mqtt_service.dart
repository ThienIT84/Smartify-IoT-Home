import 'package:flutter/material.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'dart:async';
import 'dart:convert';
import '../core/models/pzem_data.dart';

class MqttService {
  late MqttServerClient client;
  final ValueNotifier<bool> isConnected = ValueNotifier(false);
  final ValueNotifier<bool> relayState = ValueNotifier(false);
  final ValueNotifier<PzemData> pzemData = ValueNotifier(PzemData.empty());

  // Default Topics
  final String cmdTopic = 'home/livingroom/relay/set';
  final String stateTopic = 'home/livingroom/relay/state';
  final String pzemTopic = 'home/livingroom/pzem/data';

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
      await client.connect();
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
        relayState.value = pt == '1';
      } else if (topic == pzemTopic) {
        try {
          final data = jsonDecode(pt);
          pzemData.value = PzemData.fromJson(data);
        } catch (e) {
          debugPrint('Error parsing PZEM data: $e');
        }
      }
    });
  }

  void toggleRelay(bool state) {
    final builder = MqttClientPayloadBuilder();
    builder.addString(state ? '1' : '0');
    client.publishMessage(cmdTopic, MqttQos.exactlyOnce, builder.payload!);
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
  /// Returns a set of discovered topic strings like "home/livingroom/relay".
  Future<Set<String>> discoverDevices({
    Duration duration = const Duration(seconds: 10),
  }) async {
    if (!isConnected.value) return {};

    final discovered = <String>{};
    const wildcardState = 'home/+/+/state';
    const wildcardData = 'home/+/+/data';

    client.subscribe(wildcardState, MqttQos.atMostOnce);
    client.subscribe(wildcardData, MqttQos.atMostOnce);

    final sub = client.updates?.listen((messages) {
      for (final msg in messages) {
        final parts = msg.topic.split('/');
        // topic format: home/{room}/{device}/state|data
        if (parts.length == 4 && parts[0] == 'home') {
          discovered.add('${parts[0]}/${parts[1]}/${parts[2]}');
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
