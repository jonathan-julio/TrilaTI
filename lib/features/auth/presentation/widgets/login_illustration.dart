import 'package:flutter/material.dart';

class LoginIllustration extends StatelessWidget {
  const LoginIllustration({super.key});

  static const _purple = Color(0xFF8B87F2);
  static const _navy = Color(0xFF3A31C0);
  static const _blue = Color(0xFF2F5BF5);
  static const _green = Color(0xFF5CC79B);
  static const _gold = Color(0xFFF2AE45);

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 415 / 332,
      child: ClipRect(
        child: LayoutBuilder(
          builder: (context, c) {
            final w = c.maxWidth;
            final h = c.maxHeight;
            return Container(
              color: const Color(0xFFEAF0FF),
              child: Stack(
                children: [
                  _circle(w * 0.5, _purple, left: w * 0.5, top: -h * 0.1),
                  _circle(w * 0.45, _navy, left: -w * 0.1, top: h * 0.62),
                  _node(w * 0.17, _blue, Icons.check, w * 0.15, h * 0.76),
                  _node(w * 0.15, _blue, Icons.check, w * 0.38, h * 0.62),
                  _node(w * 0.17, _green, Icons.more_horiz, w * 0.58, h * 0.48),
                  _node(
                    w * 0.12,
                    Colors.white,
                    Icons.lock,
                    w * 0.45,
                    h * 0.35,
                    iconColor: _purple,
                  ),
                  _node(w * 0.15, _gold, Icons.emoji_events, w * 0.7, h * 0.15),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _circle(
    double size,
    Color color, {
    required double left,
    required double top,
  }) {
    return Positioned(
      left: left,
      top: top,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }

  Widget _node(
    double size,
    Color color,
    IconData icon,
    double left,
    double top, {
    Color iconColor = Colors.white,
  }) {
    return Positioned(
      left: left,
      top: top,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(icon, color: iconColor, size: size * 0.45),
      ),
    );
  }
}
