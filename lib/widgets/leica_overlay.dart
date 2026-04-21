import 'package:flutter/material.dart';
import '../constants.dart';
import 'leica_red_dot.dart';

class LeicaOverlay extends StatelessWidget {
  const LeicaOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Top chrome bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _ChromeBar(),
          ),
          // Bottom chrome bar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _ChromeBar(),
          ),
          // Left edge
          Positioned(
            top: 0,
            bottom: 0,
            left: 0,
            child: Container(
              width: 2,
              color: const Color(AppConstants.chromeDark).withValues(alpha:0.6),
            ),
          ),
          // Right edge
          Positioned(
            top: 0,
            bottom: 0,
            right: 0,
            child: Container(
              width: 2,
              color: const Color(AppConstants.chromeDark).withValues(alpha:0.6),
            ),
          ),
          // Center crosshair
          Center(
            child: SizedBox(
              width: 80,
              height: 80,
              child: CustomPaint(
                painter: _CrosshairPainter(),
              ),
            ),
          ),
          // Rangefinder brackets
          CustomPaint(
            painter: _RangefinderBracketsPainter(),
          ),
          // Focal length — bottom left
          Positioned(
            bottom: 56,
            left: 20,
            child: Text(
              '50mm',
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 9,
                fontWeight: FontWeight.w300,
                color: const Color(AppConstants.rangefinderGray).withValues(alpha:0.4),
              ),
            ),
          ),
          // Red dot — bottom right
          Positioned(
            bottom: 56,
            right: 20,
            child: const LeicaRedDot(size: 8),
          ),
        ],
      ),
    );
  }
}

class _ChromeBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.black, Color(AppConstants.chromeDark), Colors.black],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
    );
  }
}

class _CrosshairPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(AppConstants.filmWhite).withValues(alpha:0.3)
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;

    const gap = 8.0;
    final cx = size.width / 2;
    final cy = size.height / 2;
    final arm = size.width / 2;

    // Horizontal
    canvas.drawLine(Offset(cx - arm, cy), Offset(cx - gap, cy), paint);
    canvas.drawLine(Offset(cx + gap, cy), Offset(cx + arm, cy), paint);
    // Vertical
    canvas.drawLine(Offset(cx, cy - arm), Offset(cx, cy - gap), paint);
    canvas.drawLine(Offset(cx, cy + gap), Offset(cx, cy + arm), paint);
  }

  @override
  bool shouldRepaint(_) => false;
}

class _RangefinderBracketsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(AppConstants.filmWhite).withValues(alpha:0.2)
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;

    const inset = 60.0;
    const length = 20.0;

    // Top-left
    canvas.drawLine(Offset(inset, inset + length), Offset(inset, inset), paint);
    canvas.drawLine(Offset(inset, inset), Offset(inset + length, inset), paint);

    // Top-right
    canvas.drawLine(Offset(size.width - inset - length, inset),
        Offset(size.width - inset, inset), paint);
    canvas.drawLine(Offset(size.width - inset, inset),
        Offset(size.width - inset, inset + length), paint);

    // Bottom-left
    canvas.drawLine(Offset(inset, size.height - inset - length),
        Offset(inset, size.height - inset), paint);
    canvas.drawLine(Offset(inset, size.height - inset),
        Offset(inset + length, size.height - inset), paint);

    // Bottom-right
    canvas.drawLine(Offset(size.width - inset - length, size.height - inset),
        Offset(size.width - inset, size.height - inset), paint);
    canvas.drawLine(Offset(size.width - inset, size.height - inset),
        Offset(size.width - inset, size.height - inset - length), paint);
  }

  @override
  bool shouldRepaint(_) => false;
}
