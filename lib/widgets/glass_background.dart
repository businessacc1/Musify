import 'package:material_ui/material_ui.dart';

/// Fester dunkel-oliver Hintergrund mit dezentem gruenem Glow (Mockup v7).
/// Bewusst deckend, nicht transparent.
class GlassBackground extends StatelessWidget {
  const GlassBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF141A0E), Color(0xFF070A05), Color(0xFF050705)],
          stops: [0.0, 0.55, 1.0],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -140,
            right: -90,
            child: _Glow(color: Color(0x2EA3E635), size: 340),
          ),
          Positioned(
            top: 260,
            left: -150,
            child: _Glow(color: Color(0x1F4D7C0F), size: 320),
          ),
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, const Color(0x00000000)]),
      ),
    );
  }
}

/// Deckende Liquid-Glass-Karte: Blur-Ersatz ueber helle Kante + Glanz,
/// Alpha bewusst hoeher als frueher, damit nichts durchsichtig wirkt.
BoxDecoration glassCardDecoration({double radius = 24}) {
  return BoxDecoration(
    gradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0x2EFFFFFF), Color(0x14FFFFFF)],
    ),
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: const Color(0x40FFFFFF)),
    boxShadow: const [
      BoxShadow(color: Color(0x59000000), blurRadius: 24, offset: Offset(0, 10)),
    ],
  );
}
