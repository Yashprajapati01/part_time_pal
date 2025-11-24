import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:part_time_pal_2/features/dashboard/presentation/theme/dashboard_colors.dart';

/// Completion gauge widget showing profile completion percentage
class CompletionGauge extends StatefulWidget {
  final int completionPercent;

  const CompletionGauge({super.key, required this.completionPercent});

  @override
  State<CompletionGauge> createState() => _CompletionGaugeState();
}

class _CompletionGaugeState extends State<CompletionGauge>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _animation = Tween<double>(
      begin: 0,
      end: widget.completionPercent.toDouble(),
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _getGaugeColor(int percent) {
    if (percent >= 70) return DashboardColors.completionGreen;
    if (percent >= 40) return DashboardColors.completionYellow;
    return DashboardColors.completionRed;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SizedBox(
      width: 250,
      height: 180,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Animated gauge
          AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              return CustomPaint(
                size: const Size(200, 190),
                painter: _GaugePainter(
                  percentage: _animation.value,
                  color: _getGaugeColor(widget.completionPercent),
                ),
              );
            },
          ),

          // Center content
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.completionPercent > 85)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    "Top 15%",
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onPrimary,
                    ),
                  ),
                ),
              if (widget.completionPercent > 85) const SizedBox(height: 8),
              Text(
                '${widget.completionPercent}%',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: _getGaugeColor(widget.completionPercent),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Complete',
                style: TextStyle(
                  fontSize: 12,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double percentage;
  final Color color;

  _GaugePainter({required this.percentage, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 12;

    // Background arc
    final backgroundPaint = Paint()
      ..color = DashboardColors.borderLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi * 0.75, // Start at 135 degrees
      math.pi * 1.5, // Sweep 270 degrees (3/4 circle)
      false,
      backgroundPaint,
    );

    // Foreground arc (animated)
    final foregroundPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    final sweepAngle = (percentage / 100) * math.pi * 1.5;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi * 0.75,
      sweepAngle,
      false,
      foregroundPaint,
    );
  }

  @override
  bool shouldRepaint(_GaugePainter oldDelegate) {
    return oldDelegate.percentage != percentage || oldDelegate.color != color;
  }
}
