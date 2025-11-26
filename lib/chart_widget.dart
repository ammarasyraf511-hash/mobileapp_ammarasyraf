import 'package:flutter/material.dart';

typedef ChartPoint = ({DateTime time, double value});

class ChartWidget extends StatelessWidget {
  const ChartWidget({
    super.key,
    required this.points,
    required this.color,
    required this.label,
  });

  final List<ChartPoint> points;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [Color(0xFF1A1D24), Color(0xFF111216)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: theme.textTheme.labelLarge?.copyWith(
              letterSpacing: 1.6,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 200,
            child: points.isEmpty
                ? const Center(child: Text('No data'))
                : CustomPaint(
                    painter: _LineChartPainter(points: points, color: color),
                    child: Container(),
                  ),
          ),
        ],
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  _LineChartPainter({required this.points, required this.color});

  final List<ChartPoint> points;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.white10
      ..strokeWidth = 1;

    for (var i = 0; i <= 4; i++) {
      final dy = size.height / 4 * i;
      canvas.drawLine(Offset(0, dy), Offset(size.width, dy), gridPaint);
    }

    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final path = Path();
    final values = points.map((p) => p.value).toList();
    final minValue = values.reduce((a, b) => a < b ? a : b);
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    final range = (maxValue - minValue).abs() < 0.01 ? 1 : maxValue - minValue;

    for (var i = 0; i < points.length; i++) {
      final normalizedX = points.length == 1 ? 0.5 : i / (points.length - 1);
      final normalizedY = (points[i].value - minValue) / range;
      final dx = normalizedX * size.width;
      final dy = size.height - (normalizedY * size.height);

      if (i == 0) {
        path.moveTo(dx, dy);
      } else {
        path.lineTo(dx, dy);
      }
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) {
    return oldDelegate.points != points || oldDelegate.color != color;
  }
}
