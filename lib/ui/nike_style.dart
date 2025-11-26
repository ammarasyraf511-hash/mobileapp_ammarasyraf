import 'package:flutter/material.dart';

class NikeStyle {
  static const background = Color(0xFF0B0B0F);
  static const surface = Color(0xFF15161B);
  static const accent = Color(0xFFFF4D4D);
  static const accentSecondary = Color(0xFF4ECDC4);

  static const heroGradient = LinearGradient(
    colors: [Color(0xFF15161B), Color(0xFF1F2734)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const loginGradient = LinearGradient(
    colors: [Color(0xFF0A0A0E), Color(0xFF1A1B22), Color(0xFF0F0F13)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.5, 1.0],
  );

  static const buttonGradient = LinearGradient(
    colors: [Color(0xFFFF4D4D), Color(0xFFFF6B6B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static BoxDecoration cardShell({double radius = 28}) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      gradient: const LinearGradient(
        colors: [Color(0xFF1A1B22), Color(0xFF0F0F13)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
    );
  }

  static BoxDecoration inputFieldDecoration() {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      gradient: LinearGradient(
        colors: [
          const Color(0xFF1F2026).withValues(alpha: 0.8),
          const Color(0xFF18191F).withValues(alpha: 0.8),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      border: Border.all(
        color: Colors.white.withValues(alpha: 0.08),
        width: 1.5,
      ),
    );
  }
}
