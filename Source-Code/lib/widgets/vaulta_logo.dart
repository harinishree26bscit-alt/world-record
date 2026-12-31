import 'package:material_ui/material_ui.dart';

/// Custom vector VAULTA shield emblem paired with optional wordmark.
class VaultaLogo extends StatelessWidget {
  const VaultaLogo({
    super.key,
    this.size = 44,
    this.showWordmark = false,
    this.lightText = false,
    this.useRasterAsset = false,
  });

  final double size;
  final bool showWordmark;
  final bool lightText;
  final bool useRasterAsset;

  @override
  Widget build(BuildContext context) {
    final mark = useRasterAsset
        ? ClipRRect(
            borderRadius: BorderRadius.circular(size * 0.24),
            child: Image.asset(
              'assets/images/vaulta_logo.png',
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _VectorVaultMark(size: size),
            ),
          )
        : _VectorVaultMark(size: size);

    if (!showWordmark) return mark;

    final primaryTextColor = lightText
        ? Colors.white
        : Theme.of(context).colorScheme.onSurface;
    final subTextColor = lightText
        ? Colors.white70
        : Theme.of(context).colorScheme.onSurfaceVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        SizedBox(width: size * 0.28),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'VAULTA',
              style: TextStyle(
                color: primaryTextColor,
                fontSize: size * 0.44,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.8,
                height: 1.0,
              ),
            ),
            SizedBox(height: size * 0.06),
            Text(
              'DOCUMENT VAULT',
              style: TextStyle(
                color: subTextColor,
                fontSize: size * 0.19,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.5,
                height: 1.0,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _VectorVaultMark extends StatelessWidget {
  const _VectorVaultMark({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0E1B33), Color(0xFF162447)],
        ),
        borderRadius: BorderRadius.circular(size * 0.24),
        border: Border.all(
          color: const Color(0xFF2DD4BF).withValues(alpha: 0.35),
          width: 1,
        ),
      ),
      child: CustomPaint(
        painter: _VaultShieldPainter(),
      ),
    );
  }
}

class _VaultShieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Back layered document sheets (platinum white)
    final leftSheet = Path()
      ..moveTo(w * 0.24, h * 0.30)
      ..lineTo(w * 0.44, h * 0.44)
      ..lineTo(w * 0.42, h * 0.62)
      ..lineTo(w * 0.22, h * 0.42)
      ..close();
    final rightSheet = Path()
      ..moveTo(w * 0.76, h * 0.30)
      ..lineTo(w * 0.56, h * 0.44)
      ..lineTo(w * 0.58, h * 0.62)
      ..lineTo(w * 0.78, h * 0.42)
      ..close();
    canvas.drawPath(leftSheet, Paint()..color = const Color(0xFFF1F5F9));
    canvas.drawPath(rightSheet, Paint()..color = const Color(0xFFE2E8F0));

    // Outer teal folded V shield
    final shieldPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF2DD4BF), Color(0xFF0D9488)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final leftWing = Path()
      ..moveTo(w * 0.16, h * 0.38)
      ..lineTo(w * 0.50, h * 0.72)
      ..lineTo(w * 0.50, h * 0.84)
      ..lineTo(w * 0.32, h * 0.74)
      ..close();
    final rightWing = Path()
      ..moveTo(w * 0.84, h * 0.38)
      ..lineTo(w * 0.50, h * 0.72)
      ..lineTo(w * 0.50, h * 0.84)
      ..lineTo(w * 0.68, h * 0.74)
      ..close();
    canvas.drawPath(leftWing, shieldPaint);
    canvas.drawPath(rightWing, shieldPaint);

    // Champagne gold inner chevron & keyhole
    final goldPaint = Paint()
      ..color = const Color(0xFFF5C46B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.042
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final chevron = Path()
      ..moveTo(w * 0.32, h * 0.44)
      ..lineTo(w * 0.50, h * 0.65)
      ..lineTo(w * 0.68, h * 0.44);
    canvas.drawPath(chevron, goldPaint);

    // Keyhole fill
    final holePaint = Paint()..color = const Color(0xFFF5C46B);
    canvas.drawCircle(Offset(w * 0.50, h * 0.36), w * 0.068, holePaint);
    final stem = Path()
      ..moveTo(w * 0.47, h * 0.39)
      ..lineTo(w * 0.53, h * 0.39)
      ..lineTo(w * 0.548, h * 0.50)
      ..lineTo(w * 0.452, h * 0.50)
      ..close();
    canvas.drawPath(stem, holePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
