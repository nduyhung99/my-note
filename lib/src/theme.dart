import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

const sunshine = Color(0xFFFFD433);
const warmPaper = Color(0xFFFFFDF5);
const ink = Color(0xFF292417);
const mutedInk = Color(0xFF675C45);
const border = Color(0xFFEBE4D2);
const softYellow = Color(0xFFFFF4BE);

ThemeData noteTheme() => ThemeData(
  useMaterial3: true,
  fontFamily: 'Be Vietnam Pro',
  colorScheme: ColorScheme.fromSeed(
    seedColor: sunshine,
    surface: warmPaper,
  ).copyWith(primary: ink, onPrimary: sunshine, secondaryContainer: softYellow),
  scaffoldBackgroundColor: warmPaper,
  dividerColor: border,
  iconTheme: const IconThemeData(color: ink),
  appBarTheme: const AppBarTheme(
    backgroundColor: warmPaper,
    foregroundColor: ink,
    surfaceTintColor: Colors.transparent,
  ),
  snackBarTheme: const SnackBarThemeData(
    backgroundColor: ink,
    contentTextStyle: TextStyle(color: Colors.white),
    actionTextColor: sunshine,
    behavior: SnackBarBehavior.floating,
  ),
);

class SunriseIllustration extends StatelessWidget {
  const SunriseIllustration({super.key});

  @override
  Widget build(BuildContext context) => const ExcludeSemantics(
    child: SizedBox(
      width: 156,
      height: 170,
      child: CustomPaint(painter: _SunrisePainter()),
    ),
  );
}

class _SunrisePainter extends CustomPainter {
  const _SunrisePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 156, size.height / 170);
    final paint = Paint()..isAntiAlias = true;
    canvas.drawCircle(
      const Offset(105, 74),
      66,
      paint..color = const Color(0xFFFFE36C),
    );
    canvas.drawCircle(
      const Offset(105, 74),
      55,
      paint
        ..color = const Color(0xFFFFEFA2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );
    paint.style = PaintingStyle.fill;
    canvas.drawCircle(
      const Offset(137, 27),
      5,
      paint..color = const Color(0xFFFFF5B6),
    );
    canvas.drawCircle(
      const Offset(27, 56),
      3,
      paint..color = const Color(0xFF77550C),
    );

    canvas.save();
    canvas.translate(95, 85);
    canvas.rotate(-0.17);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-42, -47, 79, 108),
        const Radius.circular(14),
      ),
      paint..color = const Color(0xFFE6A910),
    );
    canvas.rotate(0.27);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-39, -54, 81, 108),
        const Radius.circular(14),
      ),
      paint..color = const Color(0xFFFFFADE),
    );
    canvas.drawCircle(const Offset(-14, -30), 9, paint..color = sunshine);
    for (var ray = 0; ray < 8; ray++) {
      final angle = ray * math.pi / 4;
      final direction = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        const Offset(-14, -30) + direction * 12,
        const Offset(-14, -30) + direction * 15,
        paint
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round,
      );
    }
    for (var line = 0; line < 3; line++) {
      final y = -5.0 + line * 13;
      canvas.drawLine(
        Offset(-20, y),
        Offset(line == 2 ? 3 : 23, y),
        paint
          ..color = const Color(0xFFD8C99B)
          ..strokeWidth = 3,
      );
    }
    canvas.restore();
    final star = Path()
      ..moveTo(130, 112)
      ..quadraticBezierTo(133, 125, 145, 128)
      ..quadraticBezierTo(133, 130, 130, 142)
      ..quadraticBezierTo(127, 130, 115, 128)
      ..quadraticBezierTo(127, 125, 130, 112)
      ..close();
    canvas.drawPath(star, paint..color = const Color(0xFFFFFBDF));
  }

  @override
  bool shouldRepaint(_SunrisePainter oldDelegate) => false;
}
