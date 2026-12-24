import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/pet.dart';

/// Pet co hoat anh: tho nhe, nhun len khi cham, to/nho va beo/gay theo trang thai.
/// Ca 3 pet deu tu ve bang code (khong dung hinh cua app khac).
class PetView extends StatefulWidget {
  const PetView({
    super.key,
    required this.kind,
    required this.mood,
    this.size = 200,
    this.onTap,
  });

  final PetKind kind;
  final PetMood mood;

  /// Chieu ngang khi pet o kich thuoc lon nhat.
  final double size;
  final VoidCallback? onTap;

  @override
  State<PetView> createState() => _PetViewState();
}

class _PetViewState extends State<PetView> with TickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat(reverse: true);

  late final AnimationController _hop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  @override
  void dispose() {
    _breath.dispose();
    _hop.dispose();
    super.dispose();
  }

  void _onTap() {
    _hop.forward(from: 0);
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final mood = widget.mood;
    // Pet doi lả thi nhun thap hon
    final hopHeight = mood == PetMood.starving ? 5.0 : 16.0;

    return Semantics(
      label: '${widget.kind.label}, ${mood.label}',
      button: widget.onTap != null,
      child: GestureDetector(
        onTap: _onTap,
        child: AnimatedScale(
          scale: mood.scale,
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutBack,
          alignment: Alignment.bottomCenter,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: mood.bodyWidth),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeInOut,
            builder: (context, width, _) => AnimatedBuilder(
              animation: Listenable.merge([_breath, _hop]),
              builder: (context, _) {
                final lift = math.sin(math.pi * _hop.value) * hopHeight;
                return Transform.translate(
                  offset: Offset(0, -lift),
                  child: CustomPaint(
                    size: Size(widget.size, widget.size * 110 / 120),
                    painter: PetPainter(
                      kind: widget.kind,
                      mood: mood,
                      bodyWidth: width,
                      breath: Curves.easeInOut.transform(_breath.value),
                      shadowShrink: lift / 40,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Ve pet kieu chibi (dau to, than nho) trong khung logic 120 x 110,
/// tu co gian theo kich thuoc that. Toa do ben trong tinh theo don vi ve:
/// goc (0, 0) la diem giua tren mat san, truc y huong len la so am.
class PetPainter extends CustomPainter {
  PetPainter({
    required this.kind,
    required this.mood,
    required this.bodyWidth,
    this.breath = 0,
    this.shadowShrink = 0,
  });

  final PetKind kind;
  final PetMood mood;

  /// 1 = tron nhat, ~0.54 = gay nhat.
  final double bodyWidth;

  /// 0..1, lam than phinh xep nhu dang tho.
  final double breath;

  /// 0..1, bong mo nho lai khi pet nhay len.
  final double shadowShrink;

  /// 1 don vi ve = 0.62 don vi logic: pet cao ~146 don vi ve vua khung 110.
  static const _unit = 0.62;

  static const _eye = Color(0xFF2B1A10);
  static const _white = Color(0xFFFFFFFF);
  static const _blush = Color(0x73EE6F96);
  static const _sweat = Color(0xFF85B7EB);
  static const _pale = Color(0xFFEDE6DC);

  // Vi tri cac phan (don vi ve)
  static const _headY = -90.0;
  static const _headRy = 39.0;
  static const _bodyY = -34.0;

  // ---------------------------------------------------------------------------
  // Mau
  // ---------------------------------------------------------------------------

  /// Pet cang doi thi mau cang nhat.
  double get _fade => switch (mood) {
        PetMood.tired => 0.35,
        PetMood.starving => 0.6,
        _ => 0.0,
      };

  Color _faded(Color c) => Color.lerp(c, _pale, _fade)!;

  Color get _fur => _faded(switch (kind) {
        PetKind.pig => const Color(0xFFF7A9C4),
        PetKind.cat => const Color(0xFFF8C48A),
        PetKind.dog => const Color(0xFFEDB97F),
      });

  /// Vien: cung tong voi long nhung dam hon.
  Color get _line => _faded(switch (kind) {
        PetKind.pig => const Color(0xFFD97A9C),
        PetKind.cat => const Color(0xFFD9965A),
        PetKind.dog => const Color(0xFFC98A4E),
      });

  /// Bung (va mom cho).
  Color get _light => switch (kind) {
        PetKind.pig => const Color(0xFFFBC9DA),
        PetKind.cat => const Color(0xFFFFE7C4),
        PetKind.dog => const Color(0xFFFFF1DC),
      };

  bool get _happy =>
      mood == PetMood.chubby ||
      mood == PetMood.healthy ||
      mood == PetMood.unknown;

  bool get _droopy => mood == PetMood.tired || mood == PetMood.starving;

  Paint _fill(Color c) => Paint()..color = c;

  Paint _stroke(Color c, [double width = 2]) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void _oval(
      Canvas canvas, double x, double y, double rx, double ry, Color fill,
      [Color? line]) {
    final r =
        Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2);
    canvas.drawOval(r, _fill(fill));
    if (line != null) canvas.drawOval(r, _stroke(line));
  }

  /// Net hai lop (vien + long) cho duoi meo, duoi cho.
  void _thickLine(Canvas canvas, Path path, double width) {
    canvas.drawPath(path, _stroke(_line, width + 4));
    canvas.drawPath(path, _stroke(_fur, width));
  }

  // ---------------------------------------------------------------------------
  // Ve
  // ---------------------------------------------------------------------------

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 120, size.height / 110);
    canvas.translate(60, 104);
    canvas.scale(_unit);

    final w = bodyWidth;
    // Than gay theo nhip chi; dau chi hep di mot chut de van de thuong
    final bodyRx = 31 * w;
    final bodyRy = (26 - (1 - w) * 5) * (1 + 0.04 * breath);
    final headRx = 45 * (0.8 + 0.2 * w);
    // Dau nhun xuong nhe theo nhip tho
    final headY = _headY + breath * 1.5;

    // Bong tren san
    _oval(canvas, 0, 0, (bodyRx + 8) * (1 - 0.3 * shadowShrink), 5,
        const Color(0x1F000000));

    _drawTail(canvas, bodyRx);

    // Chan (than de len phan tren)
    final footX = math.max(9.0, 14 * w);
    for (final side in const [-1.0, 1.0]) {
      _oval(canvas, side * footX, -10, 9, 6, _fur, _line);
    }

    // Than + bung
    _oval(canvas, 0, _bodyY, bodyRx, bodyRy, _fur, _line);
    _oval(
        canvas, 0, _bodyY + 7, math.min(17, bodyRx - 6), bodyRy * 0.54, _light);
    if (kind == PetKind.dog) _drawCollar(canvas, bodyRx);

    // Tai nam sau dau
    if (kind == PetKind.pig) _drawPigEars(canvas, headRx, headY);
    if (kind == PetKind.cat) _drawCatEars(canvas, headRx, headY);
    if (kind == PetKind.dog && !_droopy) {
      _drawDogEarsUp(canvas, headRx, headY);
    }

    // Dau
    _oval(canvas, 0, headY, headRx, _headRy, _fur, _line);
    switch (kind) {
      case PetKind.pig:
        // Khe bo tien tren dinh dau (heo dat)
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: Offset(0, headY - 31), width: 16, height: 4),
            const Radius.circular(2),
          ),
          _fill(_line),
        );
      case PetKind.cat:
        final stripe = _stroke(_line, 2.4);
        canvas.drawLine(Offset(-8, headY - 36), Offset(-6, headY - 27), stripe);
        canvas.drawLine(Offset(0, headY - 38), Offset(0, headY - 28), stripe);
        canvas.drawLine(Offset(8, headY - 36), Offset(6, headY - 27), stripe);
      case PetKind.dog:
        // Dom long sang tren tran
        _oval(canvas, 15, headY - 14, 14, 12, _light);
    }

    _drawFace(canvas, headY, headRx);
    // Met / doi: tai cup xuong hai ben, ve sau mat
    if (kind == PetKind.dog && _droopy) _drawDogEars(canvas, headRx, headY);
    canvas.restore();
  }

  void _drawTail(Canvas canvas, double bodyRx) {
    final x = bodyRx - 3;
    switch (kind) {
      case PetKind.pig:
        // Duoi xoan
        final path = Path()
          ..moveTo(x, -36)
          ..relativeQuadraticBezierTo(14, -2, 10, -12)
          ..relativeQuadraticBezierTo(-4, -8, -10, -2)
          ..relativeQuadraticBezierTo(-4, 6, 4, 8);
        canvas.drawPath(path, _stroke(_line, 3));
      case PetKind.cat:
        final tip = _droopy ? 10.0 : 0.0;
        final path = Path()
          ..moveTo(x - 4, -28)
          ..quadraticBezierTo(x + 26, -36, x + 18, -66 + tip)
          ..quadraticBezierTo(x + 14, -80 + tip, x + 24, -86 + tip * 1.5);
        _thickLine(canvas, path, 7);
      case PetKind.dog:
        // Vay theo nhip tho; met / doi thi cup xuong
        final wag = _droopy ? 22.0 : (breath - 0.5) * 12;
        final path = Path()
          ..moveTo(x - 4, -36)
          ..quadraticBezierTo(x + 16, -42, x + 14, -62 + wag);
        _thickLine(canvas, path, 7);
    }
  }

  /// Vong co do co the dong xu vang (hop chu de tiet kiem).
  void _drawCollar(Canvas canvas, double bodyRx) {
    final r = bodyRx * 0.84;
    final band = Path()
      ..moveTo(-r, -54)
      ..quadraticBezierTo(0, -42, r, -54);
    canvas.drawPath(band, _stroke(const Color(0xFFD85A30), 6));
    canvas.drawCircle(const Offset(0, -44), 5, _fill(const Color(0xFFF2B53A)));
    canvas.drawCircle(
        const Offset(0, -44), 5, _stroke(const Color(0xFFC98A2A), 1.5));
  }

  void _drawPigEars(Canvas canvas, double headRx, double headY) {
    final inner = _faded(const Color(0xFFEE86A8));
    for (final side in const [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(side * headRx * 0.62, headY - 28);
      // Met / doi thi tai rủ sang hai ben
      canvas.rotate(side * (_droopy ? 0.7 : 0.0));
      final outer = Path()
        ..moveTo(-side * 6, 10)
        ..quadraticBezierTo(side * -14, -22, side * 16, -6)
        ..close();
      canvas.drawPath(outer, _fill(_fur));
      canvas.drawPath(outer, _stroke(_line));
      final innerPath = Path()
        ..moveTo(-side * 2, 4)
        ..quadraticBezierTo(side * -8, -14, side * 10, -4)
        ..close();
      canvas.drawPath(innerPath, _fill(inner));
      canvas.restore();
    }
  }

  void _drawCatEars(Canvas canvas, double headRx, double headY) {
    final inner = _faded(const Color(0xFFF4A3B8));
    final droop = _droopy ? 8.0 : 0.0;
    for (final side in const [-1.0, 1.0]) {
      final base = headRx * 0.89;
      final outer = Path()
        ..moveTo(side * base, headY + 0 - 16)
        ..lineTo(side * (base - 4 + droop), headY - 54 + droop)
        ..lineTo(side * (base - 30), headY - 34)
        ..close();
      canvas.drawPath(outer, _fill(_fur));
      canvas.drawPath(outer, _stroke(_line));
      final innerPath = Path()
        ..moveTo(side * (base - 6), headY - 24)
        ..lineTo(side * (base - 8 + droop * 0.7), headY - 44 + droop * 0.7)
        ..lineTo(side * (base - 22), headY - 32)
        ..close();
      canvas.drawPath(innerPath, _fill(inner));
    }
  }

  /// Tai dung khi khoe; hoi gay thi nga ra hai ben. Ve sau dau.
  void _drawDogEarsUp(Canvas canvas, double headRx, double headY) {
    final thin = mood == PetMood.thin;
    final ear = _faded(const Color(0xFFA8693A));
    final edge = _faded(const Color(0xFF8A5530));
    final inner = _faded(const Color(0xFFE9A97C));
    for (final side in const [-1.0, 1.0]) {
      final hx = side * headRx;
      final tip =
          thin ? Offset(hx * 1.0, headY - 56) : Offset(hx * 0.78, headY - 68);
      final outer = Path()
        ..moveTo(hx * 0.28, headY - 30)
        ..quadraticBezierTo(hx * 0.42, headY - 64, tip.dx, tip.dy)
        ..quadraticBezierTo(hx * 1.04, headY - 46, hx * 0.98, headY - 12)
        ..close();
      canvas.drawPath(outer, _fill(ear));
      canvas.drawPath(outer, _stroke(edge));
      final innerPath = Path()
        ..moveTo(hx * 0.46, headY - 30)
        ..quadraticBezierTo(
            hx * 0.55, headY - 54, (tip.dx + hx * 0.7) / 2, tip.dy + 12)
        ..quadraticBezierTo(hx * 0.9, headY - 40, hx * 0.86, headY - 20)
        ..close();
      canvas.drawPath(innerPath, _fill(inner));
    }
  }

  /// Tai cup rủ xuong hai ben dau khi met / doi.
  void _drawDogEars(Canvas canvas, double headRx, double headY) {
    final ear = _faded(const Color(0xFFA8693A));
    for (final side in const [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(side * (headRx - 7), headY - 4);
      canvas.rotate(side * 0.05);
      canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: 24, height: 48),
          _fill(ear));
      canvas.restore();
    }
  }

  // ---------------------------------------------------------------------------
  // Khuon mat theo tam trang
  // ---------------------------------------------------------------------------

  void _drawFace(Canvas canvas, double headY, double headRx) {
    final eyeY = headY - 6;
    final eyeX = 17 * headRx / 45;
    final line = _stroke(_eye, 2.6);

    // Mat
    for (final side in const [-1.0, 1.0]) {
      final x = side * eyeX;
      switch (mood) {
        case PetMood.chubby:
          // Cuoi tit mat
          canvas.drawPath(
            Path()
              ..moveTo(x - 6, eyeY + 2)
              ..quadraticBezierTo(x, eyeY - 8, x + 6, eyeY + 2),
            _stroke(_eye, 3),
          );
        case PetMood.starving:
          // Mat xoay vong (choang vang)
          final swirl = Path()..moveTo(x, eyeY);
          for (var i = 1; i <= 14; i++) {
            final a = i * 0.9;
            final r = i * 0.45;
            swirl.lineTo(x + r * math.cos(a), eyeY + r * math.sin(a));
          }
          canvas.drawPath(swirl, _stroke(_eye, 1.8));
        case PetMood.tired:
          // Mat lim dim: nua tren bi mi mat che
          _oval(canvas, x, eyeY, 6, 6.5, _eye);
          canvas.drawRect(Rect.fromLTWH(x - 8, eyeY - 9, 16, 9), _fill(_fur));
          canvas.drawLine(Offset(x - 7, eyeY), Offset(x + 7, eyeY), line);
          canvas.drawCircle(Offset(x + side * 2, eyeY + 2), 1.4, _fill(_white));
        default:
          final ry = mood == PetMood.thin ? 6.5 : 7.5;
          _oval(canvas, x, eyeY, 6, ry, _eye);
          // Diem sang: lon phia tren, nho phia duoi
          canvas.drawCircle(Offset(x + 2, eyeY - 3), 2.4, _fill(_white));
          canvas.drawCircle(Offset(x - 2, eyeY + 3), 1, _fill(_white));
          if (mood == PetMood.thin) {
            // Long may chau xuong
            canvas.drawLine(Offset(x - side * 6, eyeY - 14),
                Offset(x + side * 5, eyeY - 11), _stroke(_eye, 2));
          }
      }
    }

    // Ma hong khi vui
    if (_happy) {
      final r = mood == PetMood.chubby ? 9.0 : 7.0;
      for (final side in const [-1.0, 1.0]) {
        _oval(canvas, side * (eyeX + 11), headY + 11, r, 4.5, _blush);
      }
    }

    // Mui / mom
    final double mouthY;
    switch (kind) {
      case PetKind.pig:
        _oval(canvas, 0, headY + 12, 16, 11, _faded(const Color(0xFFF48BAF)),
            _line);
        for (final dx in const [-5.0, 5.0]) {
          _oval(canvas, dx, headY + 12, 2.4, 3.6, const Color(0xFFB5577A));
        }
        mouthY = headY + 28;
      case PetKind.cat:
        final nose = Path()
          ..moveTo(-4, headY + 8)
          ..lineTo(4, headY + 8)
          ..lineTo(0, headY + 12)
          ..close();
        canvas.drawPath(nose, _fill(const Color(0xFFEE8FA6)));
        canvas.drawPath(nose, _stroke(const Color(0xFFEE8FA6), 1.5));
        final whisker = _stroke(_faded(const Color(0xFFB9824E)), 1.4);
        for (final side in const [-1.0, 1.0]) {
          final x0 = side * (headRx - 5);
          canvas.drawLine(Offset(x0, headY + 8),
              Offset(x0 + side * 16, headY + 8), whisker);
          canvas.drawLine(Offset(x0, headY + 14),
              Offset(x0 + side * 15, headY + 18), whisker);
        }
        mouthY = headY + 16;
      case PetKind.dog:
        _oval(canvas, 0, headY + 16, 20, 14, _light);
        _oval(canvas, 0, headY + 9, 6, 4.5, _eye);
        mouthY = headY + 18;
    }

    _drawMouth(canvas, mouthY);

    // Giot mo hoi khi met / doi
    if (_droopy) {
      _drawSweat(canvas, Offset(headRx * 0.78, headY - 30));
      if (mood == PetMood.starving) {
        _drawSweat(canvas, Offset(-headRx * 0.82, headY - 24));
      }
    }
  }

  void _drawMouth(Canvas canvas, double y) {
    final line = _stroke(_eye, 1.8);
    // Meo va cho co mieng chu "w", heo mieng cung
    final wMouth = kind != PetKind.pig;
    switch (mood) {
      case PetMood.chubby:
        // Ha mieng cuoi, co luoi
        final open = Path()
          ..moveTo(-7, y)
          ..quadraticBezierTo(0, y + 12, 7, y)
          ..close();
        canvas.drawPath(open, _fill(const Color(0xFF7A3B2A)));
        canvas.save();
        canvas.clipPath(open);
        _oval(canvas, 0, y + 8, 5, 4, const Color(0xFFF08AA8));
        canvas.restore();
        canvas.drawPath(open, line);
      case PetMood.healthy:
      case PetMood.unknown:
        if (wMouth) {
          canvas.drawPath(
            Path()
              ..moveTo(-6, y)
              ..quadraticBezierTo(-3, y + 4, 0, y)
              ..quadraticBezierTo(3, y + 4, 6, y),
            line,
          );
        } else {
          canvas.drawPath(
            Path()
              ..moveTo(-5, y)
              ..quadraticBezierTo(0, y + 4, 5, y),
            line,
          );
        }
        if (kind == PetKind.dog) {
          // Le luoi
          final tongue = RRect.fromRectAndCorners(
            Rect.fromLTWH(-3.5, y + 1.5, 7, 6),
            bottomLeft: const Radius.circular(3.5),
            bottomRight: const Radius.circular(3.5),
          );
          canvas.drawRRect(tongue, _fill(const Color(0xFFF08AA8)));
        }
      case PetMood.thin:
        canvas.drawLine(Offset(-4, y + 2), Offset(4, y + 2), line);
      case PetMood.tired:
        canvas.drawPath(
          Path()
            ..moveTo(-5, y + 4)
            ..quadraticBezierTo(0, y - 1, 5, y + 4),
          line,
        );
      case PetMood.starving:
        canvas.drawPath(
          Path()
            ..moveTo(-7, y + 3)
            ..quadraticBezierTo(-3.5, y, 0, y + 3)
            ..quadraticBezierTo(3.5, y + 6, 7, y + 3),
          line,
        );
    }
  }

  void _drawSweat(Canvas canvas, Offset at) {
    final drop = Path()
      ..moveTo(at.dx, at.dy)
      ..quadraticBezierTo(at.dx + 6, at.dy + 9, at.dx, at.dy + 13)
      ..quadraticBezierTo(at.dx - 6, at.dy + 9, at.dx, at.dy)
      ..close();
    canvas.drawPath(drop, _fill(_sweat));
  }

  @override
  bool shouldRepaint(PetPainter oldDelegate) =>
      oldDelegate.kind != kind ||
      oldDelegate.mood != mood ||
      oldDelegate.bodyWidth != bodyWidth ||
      oldDelegate.breath != breath ||
      oldDelegate.shadowShrink != shadowShrink;
}
