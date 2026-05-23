import 'dart:convert';
import 'package:uuid/uuid.dart';

class MeshMessage {
  final String messageId;
  final String senderPseudoName;
  final String senderDeviceId;
  final DateTime timestamp;
  final double latitude;
  final double longitude;
  final int hopCount;
  final int batteryLevel;
  final String payloadText;
  final bool isSOS;
  final DateTime receivedAt;

  MeshMessage({
    String? messageId,
    required this.senderPseudoName,
    required this.senderDeviceId,
    DateTime? timestamp,
    this.latitude = 0.0,
    this.longitude = 0.0,
    this.hopCount = 0,
    this.batteryLevel = 100,
    required this.payloadText,
    this.isSOS = false,
    DateTime? receivedAt,
  })  : messageId = messageId ?? const Uuid().v4(),
        timestamp = timestamp ?? DateTime.now(),
        receivedAt = receivedAt ?? DateTime.now();

  /// Maximum payload under 500 bytes as per spec
  String toJsonString() {
    final map = {
      'message_id': messageId,
      'sender_pseudo_name': senderPseudoName,
      'sender_device_id': senderDeviceId,
      'timestamp': timestamp.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'hop_count': hopCount,
      'battery_level': batteryLevel,
      'payload_text': payloadText,
      'is_sos': isSOS ? 1 : 0,
    };
    return jsonEncode(map);
  }

  factory MeshMessage.fromJsonString(String jsonStr, {String? receivedFrom}) {
    final map = jsonDecode(jsonStr) as Map<String, dynamic>;
    return MeshMessage(
      messageId: map['message_id'] as String,
      senderPseudoName: map['sender_pseudo_name'] as String,
      senderDeviceId: map['sender_device_id'] as String? ?? receivedFrom ?? 'unknown',
      timestamp: DateTime.parse(map['timestamp'] as String),
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
      hopCount: (map['hop_count'] as num?)?.toInt() ?? 0,
      batteryLevel: (map['battery_level'] as num?)?.toInt() ?? 0,
      payloadText: map['payload_text'] as String? ?? '',
      isSOS: (map['is_sos'] as num?)?.toInt() == 1,
    );
  }

  MeshMessage incrementHop() {
    return MeshMessage(
      messageId: messageId,
      senderPseudoName: senderPseudoName,
      senderDeviceId: senderDeviceId,
      timestamp: timestamp,
      latitude: latitude,
      longitude: longitude,
      hopCount: hopCount + 1,
      batteryLevel: batteryLevel,
      payloadText: payloadText,
      isSOS: isSOS,
    );
  }

  Map<String, dynamic> toHiveMap() {
    return {
      'message_id': messageId,
      'sender_pseudo_name': senderPseudoName,
      'sender_device_id': senderDeviceId,
      'timestamp': timestamp.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'hop_count': hopCount,
      'battery_level': batteryLevel,
      'payload_text': payloadText,
      'is_sos': isSOS ? 1 : 0,
      'received_at': receivedAt.toIso8601String(),
    };
  }

  factory MeshMessage.fromHiveMap(Map<String, dynamic> map) {
    return MeshMessage(
      messageId: map['message_id'] as String,
      senderPseudoName: map['sender_pseudo_name'] as String,
      senderDeviceId: map['sender_device_id'] as String,
      timestamp: DateTime.parse(map['timestamp'] as String),
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
      hopCount: (map['hop_count'] as num?)?.toInt() ?? 0,
      batteryLevel: (map['battery_level'] as num?)?.toInt() ?? 0,
      payloadText: map['payload_text'] as String? ?? '',
      isSOS: (map['is_sos'] as num?)?.toInt() == 1,
      receivedAt: DateTime.parse(map['received_at'] as String),
    );
  }

  @override
  String toString() {
    return 'MeshMessage($messageId, $senderPseudoName, hop=$hopCount, sos=$isSOS)';
  }
}
