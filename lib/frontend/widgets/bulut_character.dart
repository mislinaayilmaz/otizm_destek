import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';

enum BulutFace {
  /// Gözler açık, hafif gülümseme (varsayılan).
  happy,

  /// Gözler açık ve biraz büyük: çocuğu dinliyor.
  listening,

  /// Gözler kapalı, huzurlu: nefes egzersizi.
  calm,
}

/// Bulut: uygulamanın sakin sohbet arkadaşı.
///
/// Resim dosyası yerine kodla çizilir; böylece yüz ifadesi ve ağız hareketi
/// (konuşurken) akıcı biçimde değişir. Renkler yumuşak, hatlar yuvarlaktır.
class BulutCharacter extends StatelessWidget {
  const BulutCharacter({
    super.key,
    this.size = 160,
    this.face = BulutFace.happy,
    this.mouthOpen = 0,
  });

  final double size;
  final BulutFace face;

  /// 0 = kapalı gülümseme, 1 = konuşurken açık ağız.
  final double mouthOpen;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.strings.bulut,
      image: true,
      child: CustomPaint(
        size: Size(size, size * 0.78),
        painter: _BulutPainter(face: face, mouthOpen: mouthOpen),
      ),
    );
  }
}

class _BulutPainter extends CustomPainter {
  _BulutPainter({required this.face, required this.mouthOpen});

  final BulutFace face;
  final double mouthOpen;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Bulut gövdesi: üst üste binen dairelerin birleşimi.
    // Daireler tek bir dış hatta birleştirilir; yoksa içteki kesişim
    // çizgileri de görünür ve bulut, üst üste binmiş halkalar gibi durur.
    Path circle(double x, double y, double r) => Path()
      ..addOval(Rect.fromCircle(center: Offset(w * x, h * y), radius: w * r));
    final base = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.08, h * 0.42, w * 0.84, h * 0.5),
          Radius.circular(h * 0.25),
        ),
      );
    final body = [
      circle(0.3, 0.48, 0.2),
      circle(0.55, 0.36, 0.26),
      circle(0.76, 0.52, 0.17),
    ].fold(base, (shape, c) => Path.combine(PathOperation.union, shape, c));

    canvas.drawShadow(body, AppColors.sky, 10, false);
    canvas.drawPath(body, Paint()..color = Colors.white);
    canvas.drawPath(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.012
        ..color = AppColors.sky,
    );

    // Yanaklar.
    final cheek = Paint()..color = AppColors.rose;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.3, h * 0.68),
        width: w * 0.1,
        height: w * 0.06,
      ),
      cheek,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.72, h * 0.68),
        width: w * 0.1,
        height: w * 0.06,
      ),
      cheek,
    );

    // Gözler.
    final ink = Paint()
      ..color = AppColors.childText
      ..strokeCap = StrokeCap.round;
    final leftEye = Offset(w * 0.4, h * 0.56);
    final rightEye = Offset(w * 0.62, h * 0.56);
    if (face == BulutFace.calm) {
      ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.025;
      for (final eye in [leftEye, rightEye]) {
        canvas.drawArc(
          Rect.fromCenter(center: eye, width: w * 0.08, height: w * 0.06),
          0.15 * math.pi,
          0.7 * math.pi,
          false,
          ink,
        );
      }
    } else {
      final eyeH = face == BulutFace.listening ? w * 0.085 : w * 0.07;
      for (final eye in [leftEye, rightEye]) {
        canvas.drawOval(
          Rect.fromCenter(center: eye, width: w * 0.055, height: eyeH),
          ink,
        );
        canvas.drawCircle(
          eye.translate(-w * 0.008, -eyeH * 0.2),
          w * 0.012,
          Paint()..color = Colors.white,
        );
      }
    }

    // Ağız: gülümseme, konuşurken yumuşakça açılır.
    final mouthCenter = Offset(w * 0.51, h * 0.7);
    final mouth = Paint()
      ..color = AppColors.childText
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.022
      ..strokeCap = StrokeCap.round;
    if (mouthOpen > 0.05) {
      canvas.drawOval(
        Rect.fromCenter(
          center: mouthCenter.translate(0, w * 0.01),
          width: w * 0.09,
          height: w * (0.02 + 0.05 * mouthOpen),
        ),
        Paint()..color = AppColors.childText,
      );
    } else {
      canvas.drawArc(
        Rect.fromCenter(center: mouthCenter, width: w * 0.12, height: w * 0.07),
        0.1 * math.pi,
        0.8 * math.pi,
        false,
        mouth,
      );
    }
  }

  @override
  bool shouldRepaint(_BulutPainter old) =>
      old.face != face || old.mouthOpen != mouthOpen;
}
