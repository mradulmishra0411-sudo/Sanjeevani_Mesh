import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/mesh_message.dart';
import '../theme/tactical_theme.dart';

class MessageBubble extends StatelessWidget {
  final MeshMessage message;
  final bool isOwnMessage;

  const MessageBubble({
    super.key,
    required this.message,
    this.isOwnMessage = false,
  });

  @override
  Widget build(BuildContext context) {
    final timeStr = DateFormat('HH:mm:ss').format(message.timestamp);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: message.isSOS
            ? TacticalTheme.danger.withOpacity(0.15)
            : isOwnMessage
                ? TacticalTheme.primary.withOpacity(0.08)
                : TacticalTheme.surfaceLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: message.isSOS
              ? TacticalTheme.danger.withOpacity(0.4)
              : isOwnMessage
                  ? TacticalTheme.primary.withOpacity(0.3)
                  : TacticalTheme.border,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row: sender + timestamp
          Row(
            children: [
              if (message.isSOS)
                Container(
                  margin: const EdgeInsets.only(right: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: TacticalTheme.danger,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'SOS',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              Icon(
                isOwnMessage ? Icons.person : Icons.devices_other,
                size: 14,
                color: message.isSOS
                    ? TacticalTheme.danger
                    : TacticalTheme.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                message.senderPseudoName,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: message.isSOS
                      ? TacticalTheme.danger
                      : TacticalTheme.textPrimary,
                ),
              ),
              const Spacer(),
              Text(
                timeStr,
                style: TacticalTheme.monoStyle.copyWith(fontSize: 10),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Message body
          Text(
            message.payloadText,
            style: TextStyle(
              fontSize: 14,
              color: message.isSOS ? TacticalTheme.danger : TacticalTheme.textPrimary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 6),
          // Footer: metadata
          Row(
            children: [
              _metaChip('HOP ${message.hopCount}', TacticalTheme.warning),
              const SizedBox(width: 8),
              if (message.latitude != 0.0)
                _metaChip(
                  '📍 ${message.latitude.toStringAsFixed(4)}, ${message.longitude.toStringAsFixed(4)}',
                  TacticalTheme.primaryDim,
                ),
              const Spacer(),
              _metaChip('🔋 ${message.batteryLevel}%', TacticalTheme.success),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metaChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.3), width: 0.5),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w600,
          color: color,
          letterSpacing: 0.5,
          fontFamily: 'monospace',
        ),
      ),
    );
  }
}
