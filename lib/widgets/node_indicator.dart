import 'package:flutter/material.dart';
import '../theme/tactical_theme.dart';

class NodeIndicator extends StatelessWidget {
  final String deviceName;
  final bool isConnected;
  final double signalStrength; // 0.0 to 1.0
  final double distance; // in meters
  final VoidCallback? onTap;

  const NodeIndicator({
    super.key,
    required this.deviceName,
    this.isConnected = true,
    this.signalStrength = 0.7,
    this.distance = 0,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final signalColor = isConnected
        ? signalStrength > 0.5
            ? TacticalTheme.success
            : TacticalTheme.warning
        : TacticalTheme.textDim;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: TacticalTheme.surfaceLight,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isConnected ? signalColor.withOpacity(0.5) : TacticalTheme.border,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            // Signal indicator
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: signalColor,
                boxShadow: isConnected
                    ? [
                        BoxShadow(
                          color: signalColor.withOpacity(0.4),
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                      ]
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            // Device info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    deviceName,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isConnected
                          ? TacticalTheme.textPrimary
                          : TacticalTheme.textDim,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isConnected
                        ? distance > 0
                            ? '${distance.toStringAsFixed(0)}m away'
                            : 'Connected'
                        : 'Offline',
                    style: TacticalTheme.bodySmall,
                  ),
                ],
              ),
            ),
            // Signal bars
            Row(
              children: List.generate(3, (i) {
                final filled = i < (signalStrength * 3).ceil();
                return Container(
                  width: 4,
                  height: 6 + (i * 4).toDouble(),
                  margin: const EdgeInsets.symmetric(horizontal: 1),
                  decoration: BoxDecoration(
                    color: filled ? signalColor : signalColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(1),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
