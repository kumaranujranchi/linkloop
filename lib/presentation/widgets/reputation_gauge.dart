import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class ReputationGauge extends StatefulWidget {
  final double score;
  final double size;

  const ReputationGauge({
    Key? key,
    required this.score,
    this.size = 160,
  }) : super(key: key);

  @override
  State<ReputationGauge> createState() => _ReputationGaugeState();
}

class _ReputationGaugeState extends State<ReputationGauge> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _animation = Tween<double>(begin: 0, end: widget.score).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant ReputationGauge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.score != widget.score) {
      _animation = Tween<double>(begin: _animation.value, end: widget.score).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
      );
      _controller.reset();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size(widget.size, widget.size),
                painter: _GaugePainter(
                  scoreValue: _animation.value,
                  maxScore: 100,
                  trackColor: AppTheme.surfaceContainer,
                  fillColor: AppTheme.brandPurple,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _animation.value.toStringAsFixed(0),
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          fontSize: widget.size * 0.28,
                          height: 1,
                        ),
                  ),
                  Text(
                    '/100',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontSize: widget.size * 0.08,
                          color: AppTheme.secondaryText,
                        ),
                  ),
                ],
              )
            ],
          ),
        );
      },
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double scoreValue;
  final double maxScore;
  final Color trackColor;
  final Color fillColor;

  _GaugePainter({
    required this.scoreValue,
    required this.maxScore,
    required this.trackColor,
    required this.fillColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double radius = size.width / 2;
    final double strokeWidth = size.width * 0.07;
    final Offset center = Offset(radius, radius);

    final Paint trackPaint = Paint()
      ..color = trackColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final Paint fillPaint = Paint()
      ..color = fillColor
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Draw the baseline track (full 360 degree circle)
    canvas.drawCircle(center, radius - strokeWidth, trackPaint);

    // Draw the progress ring (rotating from -90 degrees)
    final double sweepAngle = 2 * pi * (scoreValue / maxScore);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - strokeWidth),
      -pi / 2,
      sweepAngle,
      false,
      fillPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) {
    return oldDelegate.scoreValue != scoreValue;
  }
}
