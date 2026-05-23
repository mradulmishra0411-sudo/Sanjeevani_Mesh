import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_nearby_connections/flutter_nearby_connections.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/mesh_message.dart';
import 'location_service.dart';

/// Service Type Identifier - must match across all devices
const String kServiceType = 'emergency-mesh';

/// Maximum hop count to prevent infinite loops
const int kMaxHops = 10;

/// Singleton service managing the entire mesh network
class MeshService extends ChangeNotifier {
  static final MeshService _instance = MeshService._internal();
  factory MeshService() => _instance;
  MeshService._internal();

  // ---------------------------------------------------------------------------
  // Dependencies
  // ---------------------------------------------------------------------------
  final NearbyService _nearby = NearbyService();
  final LocationService _location = LocationService();
  late Box _messageBox;

  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------
  String _deviceName = '';
  String get deviceName => _deviceName;

  /// Persistent unique device ID (generated once, stored in Hive)
  String _deviceId = '';
  String get deviceId => _deviceId;

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  bool _isAdvertising = false;
  bool get isAdvertising => _isAdvertising;

  bool _isDiscovering = false;
  bool get isDiscovering => _isDiscovering;

  /// All messages received in this session
  final List<MeshMessage> _messages = [];
  List<MeshMessage> get messages => List.unmodifiable(_messages);

  /// SOS messages only (filtered for quick access)
  List<MeshMessage> get sosMessages =>
      _messages.where((m) => m.isSOS).toList();

  /// Connected peer device IDs with their names
  final Map<String, String> _connectedPeers = {};
  Map<String, String> get connectedPeers => Map.unmodifiable(_connectedPeers);

  int get peerCount => _connectedPeers.length;

  // ---------------------------------------------------------------------------
  // Stream Subscriptions
  // ---------------------------------------------------------------------------
  StreamSubscription? _stateSub;
  StreamSubscription? _dataSub;
  StreamSubscription? _deviceConnectedSub;
  StreamSubscription? _deviceLostSub;

  // ---------------------------------------------------------------------------
  // Errors
  // ---------------------------------------------------------------------------
  String? _lastError;
  String? get lastError => _lastError;

  // ---------------------------------------------------------------------------
  // Initialization
  // ---------------------------------------------------------------------------
  Future<void> init({required String deviceName}) async {
    _deviceName = deviceName;

    // Open Hive box for deduplication + device identity
    _messageBox = await Hive.openBox('mesh_messages');

    // Generate or retrieve persistent device ID
    _deviceId = _messageBox.get('_device_id') as String? ?? '';
    if (_deviceId.isEmpty) {
      _deviceId = const Uuid().v4();
      await _messageBox.put('_device_id', _deviceId);
    }

    // Request location permissions (required for BLE scanning on Android 10+)
    await _location.requestPermission();

    try {
      await _nearby.init(
        serviceType: kServiceType,
        strategy: Strategy.P2P_CLUSTER,
      );
      _isInitialized = true;
      _setupListeners();
      notifyListeners();
    } catch (e) {
      _lastError = 'Init failed: $e';
      debugPrint('MeshService init error: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // Start / Stop
  // ---------------------------------------------------------------------------
  Future<void> start() async {
    if (!_isInitialized) return;
    try {
      await _nearby.startAdvertisingPeer(userName: _deviceName);
      _isAdvertising = true;

      await _nearby.startBrowsingForPeers();
      _isDiscovering = true;

      notifyListeners();
    } catch (e) {
      _lastError = 'Start failed: $e';
      debugPrint('MeshService start error: $e');
    }
  }

  Future<void> stop() async {
    try {
      await _nearby.stopAdvertisingPeer();
      _isAdvertising = false;
      await _nearby.stopBrowsingForPeers();
      _isDiscovering = false;
      notifyListeners();
    } catch (e) {
      _lastError = 'Stop failed: $e';
    }
  }

  // ---------------------------------------------------------------------------
  // Send a message into the mesh
  // ---------------------------------------------------------------------------
  Future<void> sendMessage({
    required String text,
    bool isSOS = false,
  }) async {
    final position = await _location.getCurrentLocation();

    final message = MeshMessage(
      senderPseudoName: _deviceName,
      senderDeviceId: _deviceId,
      latitude: position?.latitude ?? 0.0,
      longitude: position?.longitude ?? 0.0,
      batteryLevel: 80, // Real battery would use platform channel
      payloadText: text,
      isSOS: isSOS,
    );

    // Save locally
    await _saveMessage(message);
    _messages.add(message);

    // Broadcast to all connected peers
    final json = message.toJsonString();
    for (final deviceId in _connectedPeers.keys) {
      try {
        _nearby.sendMessage(deviceId, json);
      } catch (e) {
        debugPrint('Failed to send to $deviceId: $e');
      }
    }

    notifyListeners();
  }

  /// Send periodic SOS broadcast (called repeatedly by a timer)
  Future<void> broadcastSOS() async {
    await sendMessage(
      text: '🚨 EMERGENCY - Need help! Last known location attached.',
      isSOS: true,
    );
  }

  // ---------------------------------------------------------------------------
  // Internal: Stream Listeners
  // ---------------------------------------------------------------------------
  void _setupListeners() {
    _deviceConnectedSub = _nearby.deviceConnectedSubscription.listen((event) {
      _connectedPeers[event.deviceId] = event.userName ?? 'Unknown';
      debugPrint('Device connected: ${event.userName} (${event.deviceId})');
      notifyListeners();
    });

    _deviceLostSub = _nearby.deviceLostSubscription.listen((event) {
      _connectedPeers.remove(event.deviceId);
      debugPrint('Device lost: ${event.userName} (${event.deviceId})');
      notifyListeners();
    });

    _dataSub = _nearby.dataReceivedSubscription.listen((data) {
      _handleIncomingMessage(data.message, fromDeviceId: data.deviceId);
    });

    _stateSub = _nearby.stateChangedSubscription.listen((state) {
      debugPrint('State changed: ${state.state} for ${state.deviceId}');
    });
  }

  // ---------------------------------------------------------------------------
  // Incoming message handling with deduplication
  // ---------------------------------------------------------------------------
  void _handleIncomingMessage(String json, {required String fromDeviceId}) {
    try {
      final message = MeshMessage.fromJsonString(json, receivedFrom: fromDeviceId);

      // Deduplication: check if we've already seen this message_id
      if (_messageBox.containsKey(message.messageId)) {
        debugPrint('DEDUP: Dropping duplicate message ${message.messageId}');
        return;
      }

      // Check hop limit
      if (message.hopCount >= kMaxHops) {
        debugPrint('HOP LIMIT: Dropping message ${message.messageId} at hop ${message.hopCount}');
        return;
      }

      // Save to local cache
      _saveMessage(message);
      _messages.add(message);

      // Re-broadcast to all OTHER connected peers (relay the message)
      final relayMessage = message.incrementHop();
      final relayJson = relayMessage.toJsonString();
      for (final deviceId in _connectedPeers.keys) {
        if (deviceId != fromDeviceId) {
          try {
            _nearby.sendMessage(deviceId, relayJson);
          } catch (e) {
            debugPrint('Failed to relay to $deviceId: $e');
          }
        }
      }

      debugPrint('RECEIVED + RELAYED: ${message.messageId} from $fromDeviceId (hop ${message.hopCount})');
      notifyListeners();
    } catch (e) {
      debugPrint('Error handling message: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // Local persistence
  // ---------------------------------------------------------------------------
  Future<void> _saveMessage(MeshMessage message) async {
    await _messageBox.put(message.messageId, message.toHiveMap());
  }

  // ---------------------------------------------------------------------------
  // Load historical messages from local cache
  // ---------------------------------------------------------------------------
  Future<void> loadCachedMessages() async {
    final keys = _messageBox.keys.toList();
    keys.sort((a, b) {
      final aTime = (_messageBox.get(a) as Map)['timestamp'] as String? ?? '';
      final bTime = (_messageBox.get(b) as Map)['timestamp'] as String? ?? '';
      return aTime.compareTo(bTime);
    });

    for (final key in keys) {
      final data = _messageBox.get(key) as Map<String, dynamic>?;
      if (data != null) {
        _messages.add(MeshMessage.fromHiveMap(data));
      }
    }
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Cleanup
  // ---------------------------------------------------------------------------
  @override
  void dispose() {
    _stateSub?.cancel();
    _dataSub?.cancel();
    _deviceConnectedSub?.cancel();
    _deviceLostSub?.cancel();
    _nearby.stopAdvertisingPeer();
    _nearby.stopBrowsingForPeers();
    super.dispose();
  }
}
