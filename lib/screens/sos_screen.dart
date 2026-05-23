import 'dart:async';
import 'package:flutter/material.dart';
import '../services/mesh_service.dart';
import '../theme/tactical_theme.dart';
import '../widgets/sos_button.dart';

class SOSScreen extends StatefulWidget {
  const SOSScreen({super.key});

  @override
  State<SOSScreen> createState() => _SOSScreenState();
}

class _SOSScreenState extends State<SOSScreen> {
  final MeshService _mesh = MeshService();
  bool _isBroadcasting = false;
  Timer? _sosTimer;

  @override
  void dispose() {
    _sosTimer?.cancel();
    super.dispose();
  }

  void _toggleSOS() {
    if (_isBroadcasting) {
      // Stop SOS
      _sosTimer?.cancel();
      _sosTimer = null;
      setState(() => _isBroadcasting = false);
    } else {
      // Start SOS - send immediate + periodic broadcasts
      _mesh.broadcastSOS();
      setState(() => _isBroadcasting = true);
      _sosTimer = Timer.periodic(const Duration(seconds: 15), (_) {
        _mesh.broadcastSOS();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final sosCount = _mesh.sosMessages.length;

    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 0.8,
          colors: _isBroadcasting
              ? [
                  TacticalTheme.danger.withOpacity(0.08),
                  TacticalTheme.background,
                ]
              : [
                  TacticalTheme.background,
                  TacticalTheme.background,
                ],
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 20),

          // Status indicators
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                _statusChip(
                  'MESH: ${_mesh.peerCount} NODES',
                  _mesh.peerCount > 0
                      ? TacticalTheme.success
                      : TacticalTheme.textDim,
                ),
                const SizedBox(width: 8),
                _statusChip(
                  'HOP LIMIT: 10',
                  TacticalTheme.warning,
                ),
                const SizedBox(width: 8),
                if (sosCount > 0)
                  _statusChip(
                    'SOS RCVD: $sosCount',
                    TacticalTheme.danger,
                  ),
              ],
            ),
          ),

          const SizedBox(height: 40),

          // SOS Button
          SOSButton(
            onPressed: _toggleSOS,
            isBroadcasting: _isBroadcasting,
          ),

          const SizedBox(height: 12),

          // Status text
          Text(
            _isBroadcasting ? 'SOS ACTIVE - SEARCHING FOR HELP' : 'TAP TO SEND SOS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: _isBroadcasting
                  ? TacticalTheme.danger
                  : TacticalTheme.textDim,
              letterSpacing: 2,
            ),
          ),

          const SizedBox(height: 40),

          // Device info
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: TacticalTheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: TacticalTheme.border),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.devices, size: 16, color: TacticalTheme.textSecondary),
                    const SizedBox(width: 8),
                    Text('DEVICE STATUS', style: TacticalTheme.label),
                  ],
                ),
                const SizedBox(height: 12),
                _infoRow('Device', _mesh.deviceName),
                const SizedBox(height: 6),
                _infoRow('Advertising', _mesh.isAdvertising ? 'YES' : 'NO'),
                const SizedBox(height: 6),
                _infoRow('Discovering', _mesh.isDiscovering ? 'YES' : 'NO'),
                const SizedBox(height: 6),
                _infoRow('Connected Peers', '${_mesh.peerCount}'),
                const SizedBox(height: 6),
                _infoRow('Messages Relayed', '${_mesh.messages.length}'),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Emergency instructions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              'Messages will automatically hop through nearby devices. '
              'Stay in range of other phones to extend the mesh.',
              style: TacticalTheme.bodySmall.copyWith(fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w700,
          color: color,
          letterSpacing: 0.8,
          fontFamily: 'monospace',
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TacticalTheme.bodySmall),
        Text(
          value,
          style: TacticalTheme.monoStyle,
        ),
      ],
    );
  }
}
