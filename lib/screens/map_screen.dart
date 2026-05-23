import 'dart:math';
import 'package:flutter/material.dart';
import '../models/mesh_message.dart';
import '../services/mesh_service.dart';
import '../theme/tactical_theme.dart';
import '../widgets/node_indicator.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MeshService _mesh = MeshService();

  @override
  void initState() {
    super.initState();
    _mesh.addListener(_onMeshUpdate);
  }

  @override
  void dispose() {
    _mesh.removeListener(_onMeshUpdate);
    super.dispose();
  }

  void _onMeshUpdate() {
    if (mounted) setState(() {});
  }

  /// Calculate approximate distance from a message's coordinates
  double _calculateDistance(MeshMessage msg) {
    // Simple distance estimation based on hop count and signal
    // In production, use RSSI or actual GPS distance calculation
    return msg.hopCount * 50.0 + Random(msg.messageId.hashCode).nextDouble() * 30;
  }

  /// Estimate signal strength based on hop count
  double _estimateSignal(MeshMessage msg) {
    return (1.0 - (msg.hopCount / 10.0)).clamp(0.1, 1.0);
  }

  /// Get the last message from each unique sender
  Map<String, MeshMessage> _getUniqueSenders() {
    final senders = <String, MeshMessage>{};
    for (final msg in _mesh.messages) {
      senders[msg.senderPseudoName] = msg;
    }
    return senders;
  }

  @override
  Widget build(BuildContext context) {
    final senders = _getUniqueSenders();
    // Connected peers + any seen senders = all nodes in mesh
    final allSenders = senders.keys.toSet();
    final allNodes = <String, bool>{};
    for (final name in allSenders) {
      allNodes[name] = true;
    }
    for (final name in _mesh.connectedPeers.values) {
      allNodes[name] = true;
    }
    final nodeList = allNodes.keys.toList();

    return Column(
      children: [
        // Map view placeholder
        Expanded(
          flex: 3,
          child: Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: TacticalTheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: TacticalTheme.border),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: [
                    // Grid pattern overlay
                    CustomPaint(
                      size: Size.infinite,
                      painter: _GridPainter(),
                    ),

                    // Compass / center reference
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.my_location,
                            size: 28,
                            color: TacticalTheme.primary.withOpacity(0.6),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'YOU',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: TacticalTheme.primary.withOpacity(0.6),
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Node indicators scattered on the "map"
                    ..._buildNodeDots(nodeList.length, mapHeight: constraints.maxHeight),

                    // Bottom-left info
                    Positioned(
                      left: 12,
                      bottom: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: TacticalTheme.surfaceLight.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: TacticalTheme.border),
                        ),
                        child: Text(
                          'NODES: ${nodeList.length}',
                          style: TacticalTheme.monoStyle.copyWith(fontSize: 10),
                        ),
                      ),
                    ),

                    // "Offline Map" indicator
                    Positioned(
                      right: 12,
                      bottom: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: TacticalTheme.warning.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: TacticalTheme.warning.withOpacity(0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.info_outline, size: 10, color: TacticalTheme.warning),
                            const SizedBox(width: 4),
                            Text(
                              'OFFLINE MAP',
                              style: TextStyle(
                                fontSize: 8,
                                fontWeight: FontWeight.w700,
                                color: TacticalTheme.warning,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),

        // Node list
        Expanded(
          flex: 2,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('NEARBY NODES', style: TacticalTheme.label),
                    const Spacer(),
                    Text(
                      '${_mesh.peerCount} connected',
                      style: TacticalTheme.monoStyle.copyWith(fontSize: 10),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: nodeList.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.sensors_off,
                                size: 40,
                                color: TacticalTheme.textDim.withOpacity(0.3),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'NO NODES DETECTED',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: TacticalTheme.textDim,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Move closer to other devices\nwith the app running',
                                textAlign: TextAlign.center,
                                style: TacticalTheme.bodySmall,
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          itemCount: nodeList.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 6),
                          itemBuilder: (context, index) {
                            final name = nodeList[index];
                            final isConnected = _mesh.connectedPeers.values.contains(name);
                            final msg = senders[name];
                            final distance = msg != null ? _calculateDistance(msg) : 0.0;
                            final signal = msg != null ? _estimateSignal(msg) : 0.3;
                            return NodeIndicator(
                              deviceName: name,
                              isConnected: isConnected,
                              signalStrength: signal,
                              distance: distance,
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildNodeDots(int count, {required double mapHeight}) {
    if (count == 0 || mapHeight <= 0) return [];

    final dots = <Widget>[];
    final rng = Random();
    final mapWidth = MediaQuery.of(context).size.width - 32; // margin padding

    for (int i = 0; i < min(count, 8); i++) {
      final x = 0.15 + rng.nextDouble() * 0.7;
      final y = 0.15 + rng.nextDouble() * 0.7;
      final size = 6.0 + rng.nextDouble() * 8;

      dots.add(
        Positioned(
          left: x * mapWidth,
          top: y * mapHeight,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: TacticalTheme.primary.withOpacity(0.5 + rng.nextDouble() * 0.3),
              border: Border.all(
                color: TacticalTheme.primary.withOpacity(0.8),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: TacticalTheme.primary.withOpacity(0.2),
                  blurRadius: 6,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
        ),
      );
    }
    return dots;
  }
}

/// Grid pattern painter for the map background
class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = TacticalTheme.border.withOpacity(0.3)
      ..strokeWidth = 0.5;

    const gridSize = 40.0;

    // Vertical lines
    for (double x = 0; x < size.width; x += gridSize) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    // Horizontal lines
    for (double y = 0; y < size.height; y += gridSize) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // Center crosshair
    final centerPaint = Paint()
      ..color = TacticalTheme.primary.withOpacity(0.2)
      ..strokeWidth = 1;

    final cx = size.width / 2;
    final cy = size.height / 2;
    canvas.drawLine(Offset(cx - 20, cy), Offset(cx + 20, cy), centerPaint);
    canvas.drawLine(Offset(cx, cy - 20), Offset(cx, cy + 20), centerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
