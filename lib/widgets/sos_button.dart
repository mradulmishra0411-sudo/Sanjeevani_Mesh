import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/tactical_theme.dart';

class SOSButton extends StatefulWidget {
  final VoidCallback onPressed;
  final bool isBroadcasting;

  const SOSButton({
    super.key,
    required this.onPressed,
    this.isBroadcasting = false,
  });

  @override
  State<SOSButton> createState() => _SOSButtonState();
}

class _SOSButtonState extends State<SOSButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: widget.isBroadcasting ? _pulseAnimation.value : 1.0,
          child: child,
        );
      },
      child: GestureDetector(
        onTap: widget.onPressed,
        child: Container(
          width: 180,
          height: 180,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: widget.isBroadcasting
                  ? [
                      TacticalTheme.danger,
                      TacticalTheme.dangerDim,
                      TacticalTheme.dangerDim.withOpacity(0.8),
                    ]
                  : [
                      TacticalTheme.dangerDim,
                      TacticalTheme.danger.withOpacity(0.3),
                      TacticalTheme.background,
                    ],
              stops: const [0.3, 0.7, 1.0],
            ),
            boxShadow: widget.isBroadcasting
                ? [
                    BoxShadow(
                      color: TacticalTheme.danger.withOpacity(0.5),
                      blurRadius: 40,
                      spreadRadius: 10,
                    ),
                    BoxShadow(
                      color: TacticalTheme.danger.withOpacity(0.3),
                      blurRadius: 80,
                      spreadRadius: 20,
                    ),
                  ]
                : [
                    BoxShadow(
                      color: TacticalTheme.danger.withOpacity(0.2),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
            border: Border.all(
              color: widget.isBroadcasting
                  ? TacticalTheme.danger
                  : TacticalTheme.danger.withOpacity(0.4),
              width: 3,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.warning_rounded,
                color: Colors.white,
                size: 48,
              ),
              const SizedBox(height: 4),
              Text(
                widget.isBroadcasting ? 'SENDING\nSOS' : 'SOS',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: widget.isBroadcasting ? 18 : 28,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 3,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
