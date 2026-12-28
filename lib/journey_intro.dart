import 'dart:math' as math;
import 'package:flutter/material.dart';

class JourneyIntro extends StatelessWidget {
  const JourneyIntro({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 2650),
        child: child,
        builder: (_, t, home) {
          if (t == 1) return home!;
          final zoom =
              const Interval(.48, .94, curve: Curves.easeInCubic).transform(t);
          final reveal =
              const Interval(.69, 1, curve: Curves.easeInOutCubic).transform(t);
          return AbsorbPointer(
              child: ClipRect(
                  child: Stack(fit: StackFit.expand, children: [
            Transform.scale(
                scale: 1 + zoom * 10,
                alignment: const Alignment(0, -.08),
                child:
                    CustomPaint(painter: JourneyFrame((t / .64).clamp(0, 1)))),
            if (reveal > 0)
              ClipPath(
                  clipper: _Pages(reveal),
                  child:
                      Transform.scale(scale: .86 + .14 * reveal, child: home))
          ])));
        });
  }
}

class _Pages extends CustomClipper<Path> {
  final double t;
  _Pages(this.t);
  @override
  Path getClip(Size s) {
    final x = s.width / 2,
        y = s.height * .46,
        w = x * t * 1.1,
        h = s.height * .72 * t;
    return Path()
      ..moveTo(x, y - h * .8)
      ..quadraticBezierTo(x + w * .35, y - h, x + w, y - h)
      ..lineTo(x + w, y + h)
      ..quadraticBezierTo(x + w * .4, y + h * .78, x, y + h)
      ..quadraticBezierTo(x - w * .4, y + h * .78, x - w, y + h)
      ..lineTo(x - w, y - h)
      ..quadraticBezierTo(x - w * .35, y - h, x, y - h * .8)
      ..close();
  }

  @override
  bool shouldReclip(_Pages old) => old.t != t;
}

class JourneyFrame extends CustomPainter {
  const JourneyFrame(this.t);
  final double t;
  static const cream = Color(0xfffff3de),
      gold = Color(0xffffac64),
      lilac = Color(0xffcbb0ff);
  double ease(double start, double end) => Curves.easeInOutCubic
      .transform(((t - start) / (end - start)).clamp(0, 1));
  @override
  void paint(Canvas c, Size size) {
    final w = size.width, h = size.height;
    final p = Paint()
      ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xff19142f), Color(0xff302455), Color(0xff8055ac)])
          .createShader(Offset.zero & size);
    c.drawRect(Offset.zero & size, p);
    p.shader = null;
    void star(double x, double y, double r, Color color) {
      c.save();
      c.translate(x, y);
      c.scale(r);
      c.drawPath(
          Path()
            ..moveTo(0, -1)
            ..quadraticBezierTo(.06, -.06, 1, 0)
            ..quadraticBezierTo(.06, .06, 0, 1)
            ..quadraticBezierTo(-.06, .06, -1, 0)
            ..quadraticBezierTo(-.06, -.06, 0, -1),
          p..color = color);
      c.restore();
    }

    final rand = math.Random(42);
    for (int i = 0; i < 80; i++) {
      final x = rand.nextDouble(), y = rand.nextDouble();
      if (x > .12 && x < .88 && y > .24 && y < .77) continue;
      star(w * x, h * (y - .05 * t), (.8 + rand.nextDouble() * 2.6) * w / 420,
          cream.withOpacity(.45 + .35 * math.sin(10 * t + i)));
    }
    c.save();
    c.scale(w / 360, h / 640);
    for (int i = 0; i < 3; i++) {
      c.save();
      c.translate(
          0, (1 - ease(.04 * i, .52 + .07 * i)) * 75 + 6 * math.sin(t * 3 + i));
      final ridge = Path()..moveTo(0, 650);
      for (int x = 0; x <= 360; x += 2) {
        ridge.lineTo(
            x.toDouble(),
            500 +
                38.0 * i +
                41 * math.sin(x * .011) +
                20 * math.sin(x * .024 + i * 3 + t * .7));
      }
      ridge.lineTo(360, 650);
      ridge.close();
      c.drawPath(
          ridge,
          p
            ..color = const [
              Color(0xff664796),
              Color(0xff493472),
              Color(0xff291e4d)
            ][i]);
      c.restore();
    }
    c.restore();
    c.save();
    c.translate(w / 2, h * .435);
    final unit = math.min(w / 285, h / 450);
    c.scale(unit);
    c.translate(-64, -64);
    final sun = ease(.2, .54);
    final center = Offset(64, 84 - 41 * sun);
    p.shader = RadialGradient(
            colors: [gold.withOpacity(.32 * sun), gold.withOpacity(0)])
        .createShader(Rect.fromCircle(center: center, radius: 67));
    c.drawCircle(center, 67, p);
    p.shader = null;
    c.drawCircle(center, 17 * sun, p..color = gold);
    for (int i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      final v = Offset(math.cos(a), math.sin(a));
      final m = ease(.28, .62);
      c.drawLine(
          center + v * (17 + 33 * m * m),
          center + v * (17 + 33 * m),
          p
            ..strokeWidth = 1.3
            ..color = gold.withOpacity(1 - m));
    }
    for (int side in [-1, 1]) {
      c.save();
      c.translate(64, 99);
      c.scale(-side.toDouble(), 1);
      for (int i = 0; i < 3; i++) {
        final a =
            ease(.02 + i * .062 + (side == 1 ? 0.028 : 0), .34 + i * .062);
        if (a == 0) continue;
        c.save();
        c.scale(a, 1);
        c.translate(-64, -99);
        final path = i == 0
            ? (Path()
              ..moveTo(20, 87)
              ..quadraticBezierTo(42, 87, 56, 102)
              ..quadraticBezierTo(38, 95, 20, 95)
              ..close())
            : (Path()
              ..moveTo(20, 42 - 30 * (1 - a))
              ..quadraticBezierTo(46, 44 - 17 * (1 - a), 61, 65)
              ..lineTo(61, 99)
              ..quadraticBezierTo(44, 80, 20, 79 - 30 * (1 - a))
              ..close());
        c.drawPath(
            path,
            p
              ..color = i == 0
                  ? gold
                  : i == 1
                      ? const Color(0xff9d77df)
                      : side < 0
                          ? cream
                          : lilac);
        c.restore();
      }
      c.restore();
    }
    final flare = ease(.43, .63);
    c.save();
    c.translate(91, 27);
    c.rotate((flare - 1) * 1.57);
    star(0, 0, 12 * flare + 5 * math.sin(math.pi * flare), cream);
    c.restore();
    c.restore();
    void label(String text, double y, double fs, double start, Color color,
        double spacing) {
      final a = ease(start, start + .23);
      final tp = TextPainter(
          text: TextSpan(
              text: text,
              style: TextStyle(
                  fontFamily: fs > 20 ? 'NotoSerif' : 'NotoSans',
                  fontWeight: FontWeight.bold,
                  fontSize: fs * unit,
                  letterSpacing: spacing * unit,
                  color: color.withOpacity(a * (1 - ease(.81, .97))))),
          textDirection: TextDirection.ltr)
        ..layout();
      tp.paint(
          c, Offset((w - tp.width) / 2, h * .435 + (y + 14 * (1 - a)) * unit));
      tp.dispose();
    }

    label('BookJourney', 50, 30, .37, cream, -.9);
    label('КІТАП КЛУБЫ', 98, 10, .51, gold, 2.5);
  }

  @override
  bool shouldRepaint(JourneyFrame oldDelegate) => oldDelegate.t != t;
}
