import 'package:flutter/material.dart';

// Curved bottom edge for the dashboard header.
class HeaderCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..lineTo(0, h - 30)
      ..quadraticBezierTo(w * 0.30, h + 8, w * 0.62, h - 22)
      ..quadraticBezierTo(w * 0.85, h - 40, w, h - 46)
      ..lineTo(w, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

// Soft wave drawn at the bottom of the dashboard page.
class PageWavePainter extends CustomPainter {
  final Color color;
  const PageWavePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final back = Path()
      ..moveTo(0, h * 0.45)
      ..cubicTo(w * 0.30, h * 0.05, w * 0.65, h * 0.85, w, h * 0.25)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(back, Paint()..color = color.withValues(alpha: 0.35));

    final front = Path()
      ..moveTo(0, h * 0.70)
      ..cubicTo(w * 0.35, h * 0.35, w * 0.70, h * 1.00, w, h * 0.55)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(front, Paint()..color = color.withValues(alpha: 0.55));
  }

  @override
  bool shouldRepaint(covariant PageWavePainter oldDelegate) => oldDelegate.color != color;
}

// Small wave drawn inside the bottom of each summary card.
class CardWavePainter extends CustomPainter {
  final Color color;
  const CardWavePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(0, h * 0.80)
      ..cubicTo(w * 0.35, h * 0.95, w * 0.65, h * 0.55, w, h * 0.62)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant CardWavePainter oldDelegate) => oldDelegate.color != color;
}
