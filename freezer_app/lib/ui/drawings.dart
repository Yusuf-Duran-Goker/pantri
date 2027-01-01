import 'package:freezer_app/domain/food.dart';
import 'package:freezer_app/ui/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_parsing/path_parsing.dart';

/// Turns SVG path data into a [Path]. The drawings are shared with the design
/// files, so they stay in that form.
Path _path(String data) {
  final path = _PathBuilder();
  writeSvgPathDataToPath(data, path);
  return path.path;
}

class _PathBuilder extends PathProxy {
  final path = Path();

  @override
  void moveTo(double x, double y) => path.moveTo(x, y);
  @override
  void lineTo(double x, double y) => path.lineTo(x, y);
  @override
  void cubicTo(
    double x1,
    double y1,
    double x2,
    double y2,
    double x,
    double y,
  ) => path.cubicTo(x1, y1, x2, y2, x, y);
  @override
  void close() => path.close();
}

Paint _fill(Color color) => Paint()..color = color;

Paint _stroke(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

// Foods, on a 48 by 48 grid: a shape and its details.

final _foods = {
  for (final MapEntry(:key, value: (shape, details)) in const {
    FoodArt.chicken: (
      'M19 8c9-5 21 1 22 11 1 9-7 16-15 16-4 0-6 0-8 2l-6-6c2-2 2-4 2-8 0-7 1-12 5-15z',
      'M11 32l5 5-3 3c1 4-5 6-7 2-4-2-2-8 2-7zM24 13c5-2 10 0 12 5-4-2-8-3-12-1-2 1-3-3 0-4z',
    ),
    FoodArt.beef: (
      'M4 18c0-3 2-5 5-5h30c3 0 5 2 5 5l-3 18c0 3-2 4-5 4H12c-3 0-5-1-5-4z',
      'M11 21c0-2 2-3 4-2 2-3 6-3 8-1 3-2 6-1 7 1 3-2 7 0 6 3 3 2 1 5-1 5 0 3-4 4-6 2-2 3-6 3-8 1-3 2-6 1-7-1-3 1-5-2-3-4-1-1-1-3 0-4z',
    ),
    FoodArt.steak: (
      'M9 13C16 4 33 4 40 13c6 9 1 19-8 20-5 1-6 3-9 7-4 5-13 4-16-3-3-8-2-18 2-24z',
      'M18 13h15c4 0 4 6 0 6h-5v9c0 4-6 4-6 0v-9h-4c-4 0-4-6 0-6z',
    ),
    FoodArt.soup: (
      'M4 25h40c0 9-6 15-12 17H16C10 40 4 34 4 25z',
      'M8 22c2-3 7-5 16-5s14 2 16 5zM17 13c-3-3 2-4 0-8 5 3 1 5 3 8zM28 13c-3-3 2-4 0-8 5 3 1 5 3 8z',
    ),
    FoodArt.pizza: (
      'M24 45L8 16c10-5 22-5 32 0z',
      'M5 12C15 4 33 4 43 12c2 2-1 6-4 4-9-5-21-5-30 0-3 2-6-2-4-4zM19 20a3.5 3.5 0 1 0 .1 0zM29 21a3.5 3.5 0 1 0 .1 0zM24 30a3.5 3.5 0 1 0 .1 0z',
    ),
    FoodArt.box: (
      'M8 19h32l-3 19c0 3-2 4-4 4H15c-2 0-4-1-4-4z',
      'M7 9h34c4 0 4 8 0 8H7c-4 0-4-8 0-8zM18 26h12c3 0 3 5 0 5H18c-3 0-3-5 0-5z',
    ),
  }.entries)
    key: (shape: _path(shape), details: _path(details)),
};

void _paintFood(Canvas canvas, FoodArt art, Color shape, Color details) {
  final food = _foods[art]!;
  canvas
    ..drawPath(food.shape, _fill(shape))
    ..drawPath(food.details, _fill(details));
}

/// A food's small picture. The name always stands next to it, so a screen
/// reader skips it.
class FoodIcon extends StatelessWidget {
  const FoodIcon(
    this.art, {
    required this.size,
    this.details = Palette.white,
    super.key,
  });

  final FoodArt art;
  final double size;
  final Color details;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _FoodPainter(art, details));
}

class _FoodPainter extends CustomPainter {
  const _FoodPainter(this.art, this.details);

  final FoodArt art;
  final Color details;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48);
    _paintFood(canvas, art, Palette.night, details);
  }

  @override
  bool shouldRepaint(_FoodPainter old) =>
      art != old.art || details != old.details;
}

// The penguin, on a 214 by 236 grid.

final _feet = _path(
  'M72 218c-16 0-26 6-26 14h52c0-9-9-14-26-14zM142 218c-16 0-26 6-26 14h52c0-9-9-14-26-14z',
);
final _body = _path(
  'M100 14c-4-6-3-11 2-13 1 5 4 6 6 2 5 2 7 7 5 12zM107 10c46 0 70 34 72 84 2 34 8 52 8 76 0 36-30 54-80 54s-80-18-80-54c0-24 6-42 8-76 2-50 26-84 72-84z',
);
final _belly = _path(
  'M107 98c34 0 58 26 58 64 0 32-22 50-58 50s-58-18-58-50c0-38 24-64 58-64z',
);
final _face = _path(
  'M78 40c14 0 24 8 29 18 5-10 15-18 29-18 17 0 27 13 27 29 0 22-20 37-56 37S51 91 51 69c0-16 10-29 27-29z',
);
final _eyes = _path('M80 62a8 9 0 1 0 .1 0zM134 62a8 9 0 1 0 .1 0z');
final _eyeShine = _path('M83 65a3 3 0 1 0 .1 0zM137 65a3 3 0 1 0 .1 0z');
final _smilingEyes = _path('M72 73q8-11 16 0M126 73q8-11 16 0');
final _pleadingBrows = _path('M68 56l16-7M146 56l-16-7');
final _beak = _path('M93 82c5-6 23-6 28 0 1 7-7 14-14 14s-15-7-14-14z');
final _openBeak = _path('M91 80c5-7 27-7 32 0 2 14-7 24-16 24s-18-10-16-24z');
final _mouth = _path('M97 86c5-3 15-3 20 0 0 8-5 13-10 13s-10-5-10-13z');
final _cheeks = _path('M62 87a8 5 0 1 0 .1 0zM152 87a8 5 0 1 0 .1 0z');
final _wings = _path(
  'M42 122C20 140 28 170 66 166M172 122C194 140 186 170 148 166',
);
final _wingsOnBelly = _path(
  'M42 122C24 146 44 176 84 172M172 122C190 146 170 176 130 172',
);

enum PenguinMood { calm, happy, hungry }

class Penguin extends StatelessWidget {
  const Penguin({
    this.food,
    this.mood = PenguinMood.calm,
    this.width = 214,
    super.key,
  });

  final FoodArt? food;
  final PenguinMood mood;
  final double width;

  static const _grid = Size(214, 236);

  /// Height of the head, down to below the beak, for [width].
  static double headHeight(double width) => width * 108 / _grid.width;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: switch (mood) {
      PenguinMood.hungry => 'Hungry penguin',
      PenguinMood.happy => 'Happy penguin',
      PenguinMood.calm => 'Penguin',
    },
    child: CustomPaint(
      size: _grid * (width / _grid.width),
      painter: _PenguinPainter(food, mood),
    ),
  );
}

class _PenguinPainter extends CustomPainter {
  const _PenguinPainter(this.food, this.mood);

  final FoodArt? food;
  final PenguinMood mood;

  @override
  void paint(Canvas canvas, Size size) {
    final night = _fill(Palette.night);
    final white = _fill(Palette.white);
    final coral = _fill(Palette.coral);
    final hungry = mood == PenguinMood.hungry;
    canvas
      ..scale(size.width / Penguin._grid.width)
      ..drawPath(_feet, coral)
      ..drawPath(_body, night)
      ..drawPath(_belly, white)
      ..drawPath(_face, white);
    if (mood == PenguinMood.happy) {
      canvas.drawPath(_smilingEyes, _stroke(Palette.night, 5));
    } else {
      canvas
        ..drawPath(_eyes, night)
        ..drawPath(_eyeShine, white);
    }
    if (hungry) canvas.drawPath(_pleadingBrows, _stroke(Palette.night, 5));
    canvas.drawPath(hungry ? _openBeak : _beak, coral);
    if (hungry) canvas.drawPath(_mouth, night);
    canvas.drawPath(_cheeks, _fill(const Color(0xFFFFA8C5)));
    if (food case final food?) {
      canvas
        ..save()
        ..translate(68, 124)
        ..scale(1.62);
      _paintFood(canvas, food, Palette.coral, Palette.sun);
      canvas.restore();
    }
    canvas.drawPath(
      hungry ? _wingsOnBelly : _wings,
      _stroke(Palette.night, 26),
    );
  }

  @override
  bool shouldRepaint(_PenguinPainter old) =>
      food != old.food || mood != old.mood;
}

/// Line icons, on a 24 by 24 grid.
enum Glyph {
  back('M19 12H5M11 5l-7 7 7 7'),
  down('M6 9l6 6 6-6'),
  fork('M8 3v5a4 4 0 0 0 8 0V3M12 3v18'),
  minus('M5 12h14'),
  plus('M12 5v14M5 12h14'),
  pencil('M4 20l1-5L16 4l4 4L9 19zM13 7l4 4'),
  next('M9 5l7 7-7 7'),
  save('M12 3v12M6 10l6 6 6-6M4 21h16'),
  open('M12 16V4M6 9l6-6 6 6M4 21h16'),
  settings(
    'M4 7h9M19 7h1M4 17h1M11 17h9M16 4.5a2.5 2.5 0 1 0 .01 0'
    'M8 14.5a2.5 2.5 0 1 0 .01 0',
  );

  const Glyph(this.data);

  final String data;
}

final _glyphs = {for (final glyph in Glyph.values) glyph: _path(glyph.data)};

class LineIcon extends StatelessWidget {
  const LineIcon(this.glyph, {this.size = 24, this.weight = 2.5, super.key});

  final Glyph glyph;
  final double size;
  final double weight;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _GlyphPainter(glyph, weight),
  );
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.glyph, this.weight);

  final Glyph glyph;
  final double weight;

  @override
  void paint(Canvas canvas, Size size) => canvas
    ..scale(size.width / 24)
    ..drawPath(_glyphs[glyph]!, _stroke(Palette.night, weight));

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      glyph != old.glyph || weight != old.weight;
}
