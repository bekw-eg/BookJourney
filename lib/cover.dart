import 'package:flutter/material.dart';

class Cover extends CustomPainter {
  final int index;
  const Cover(this.index);
  static const colors = [
    [0xff302455, 0xff8664bd, 0xff563d91, 0xffffae69],
    [0xff703243, 0xffeb9066, 0xffbc5053, 0xffffda91],
    [0xff173952, 0xff5ba4bb, 0xff316684, 0xffffd895],
    [0xff363566, 0xff9094ed, 0xff5657be, 0xffffc693],
    [0xff254246, 0xff80b39c, 0xff387776, 0xffffb688],
  ];
  @override
  void paint(Canvas c, Size size) {
    final palette = colors[index].map((v) => Color(v)).toList();
    final p = Paint()..color = palette.first;
    c.drawRect(Offset.zero & size, p);
    c.translate(0, size.height - 90);
    c.scale(size.width / 300, 1);
    final sun = index.isEven ? 224.0 : 76.0;
    c.drawCircle(Offset(sun, 48), 31, p..color = palette.last);
    for (final point in [
      const Offset(30, 30),
      const Offset(164, 18),
      const Offset(270, 12),
      const Offset(122, 39)
    ]) {
      c.drawPath(
          (Path()
                ..moveTo(0, -5)
                ..lineTo(1, -1)
                ..lineTo(5, 0)
                ..lineTo(1, 1)
                ..lineTo(0, 5)
                ..lineTo(-1, 1)
                ..lineTo(-5, 0)
                ..lineTo(-1, -1)
                ..close())
              .shift(point),
          p);
      c.drawCircle(point, 1.6, p);
    }
    if (index.isOdd) {
      c.translate(300, 0);
      c.scale(-1, 1);
    }
    c.drawPath(
        Path()
          ..moveTo(0, 54)
          ..lineTo(42, 38)
          ..lineTo(68, 48)
          ..lineTo(94, 30)
          ..lineTo(175, 69)
          ..lineTo(300, 34)
          ..lineTo(300, 90)
          ..lineTo(0, 90)
          ..close(),
        p..color = palette[1]);
    c.drawPath(
        Path()
          ..moveTo(0, 44)
          ..cubicTo(90, 42, 140, 99, 300, 49)
          ..lineTo(300, 90)
          ..lineTo(0, 90)
          ..close(),
        p..color = palette[2]);
    c.drawPath(
        Path()
          ..moveTo(0, 76)
          ..cubicTo(105, 115, 230, 38, 300, 69)
          ..lineTo(300, 90)
          ..lineTo(0, 90)
          ..close(),
        p..color = palette.first);
    c.drawPath(
        Path()
          ..moveTo(225, 66)
          ..quadraticBezierTo(145, 71, 183, 79)
          ..quadraticBezierTo(203, 85, 160, 90)
          ..lineTo(122, 90)
          ..quadraticBezierTo(180, 85, 166, 80)
          ..quadraticBezierTo(143, 70, 225, 66),
        p..color = palette.last);
  }

  @override
  bool shouldRepaint(Cover oldDelegate) => oldDelegate.index != index;
}
