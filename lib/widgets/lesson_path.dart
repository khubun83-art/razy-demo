import 'package:flutter/material.dart';

import '../data/courses.dart';
import '../data/discord_docs.dart';
import '../data/en_titles.dart';
import '../data/lang.dart';
import '../pages/docs_page.dart';
import '../pages/guide_page.dart';
import '../pages/lesson_page.dart';
import '../state/progress.dart';
import '../theme.dart';
import 'smooth_page_route.dart';

/// A trail over the mountains. Every lesson has two stops: read its document,
/// then practise.
class LessonPath extends StatefulWidget {
  const LessonPath({super.key, required this.course});

  final Course course;

  @override
  State<LessonPath> createState() => _LessonPathState();
}

class _LessonPathState extends State<LessonPath> {
  /// Where the learner is, for the jump button.
  final _here = GlobalKey();

  /// Stops in a unit of five lessons: read and practise each.
  static const _perUnit = 10;

  void _jump() {
    final here = _here.currentContext;
    if (here == null) return;
    Scrollable.ensureVisible(
      here,
      alignment: .4,
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeInOutCubic,
    );
  }

  static const _offsets = [0.0, 0.5, 0.75, 0.3, -0.3, -0.75, -0.5];

  @override
  Widget build(BuildContext context) {
    final course = widget.course;
    final progress = ProgressScope.of(context);
    final next = progress.nextLessonIndex(course);
    final stops = <_Stop>[];
    if (course.id == pythonCourse.id) {
      final readAll = List.generate(
        discordDocs.length,
        (i) => progress.hasRead('doc-$i'),
      ).every((read) => read);
      stops.add(
        _Stop(
          key: const ValueKey('chapter-0'),
          icon: Icons.auto_stories_rounded,
          title: tr(
            context,
            'บท 0: รู้จัก discord.py',
            'Chapter 0: meet discord.py',
          ),
          subtitle: tr(context, 'อ่านทีละขั้น', 'Read step by step'),
          done: readAll,
          unlocked: true,
          current: false,
          locked: '',
          page: () => const DocsPage(),
        ),
      );
    }
    for (var i = 0; i < course.lessons.length; i++) {
      final lesson = course.lessons[i];
      final unlocked = progress.isUnlocked(course, i);
      final done = progress.isCompleted(course.id, lesson.id);
      final read =
          done ||
          progress.hasRead(lesson.id) ||
          i < progress.startAt(course.id);
      stops.add(
        _Stop(
          key: ValueKey('lesson-${lesson.id}'),
          icon: Icons.menu_book_rounded,
          title: trTitle(context, lesson.title),
          subtitle: tr(context, 'อ่านก่อน', 'Read first'),
          done: done || progress.hasRead(lesson.id),
          unlocked: unlocked,
          current: i == next && !read,
          locked: tr(
            context,
            'เรียนบทก่อนหน้าให้จบเพื่อปลดล็อก',
            'Finish the lesson before to unlock',
          ),
          page: () => GuidePage(course: course, lesson: lesson),
        ),
      );
      stops.add(
        _Stop(
          key: ValueKey('practice-${lesson.id}'),
          icon: lesson.icon,
          title:
              '${tr(context, 'ฝึก', 'Practise')}: ${trTitle(context, lesson.subtitle)}',
          subtitle: tr(context, 'ทำแบบฝึก', 'Practise'),
          done: done,
          unlocked: unlocked && read,
          current: i == next && read,
          locked: tr(
            context,
            'อ่านเอกสารของบทนี้ก่อน',
            'Read this lesson first',
          ),
          page: () => LessonPage(course: course, lesson: lesson),
        ),
      );
    }

    double offset(int i) => _offsets[i % _offsets.length];
    // Chapter 0 comes before the lesson pairs.
    final intro = course.id == pythonCourse.id ? 1 : 0;
    final here = stops.indexWhere((s) => s.current);
    // Its own layer, so scrolling does not repaint the scenery.
    return RepaintBoundary(
      child: CustomPaint(
        painter: _MountainPainter(
          context.colors.mountain,
          context.colors.background,
          night: Theme.of(context).brightness == Brightness.dark,
        ),
        child: Column(
          children: [
            if (here > 4)
              OutlinedButton.icon(
                onPressed: _jump,
                style: OutlinedButton.styleFrom(
                  backgroundColor: context.colors.surface,
                ),
                icon: const Icon(Icons.my_location_rounded, size: 18),
                label: Text(tr(context, 'ไปที่บทของฉัน', 'Go to my lesson')),
              ),
            for (var i = 0; i < stops.length; i++) ...[
              if (i >= intro && (i - intro) % _perUnit == 0)
                _UnitSign(
                  number: (i - intro) ~/ _perUnit + 1,
                  stops: stops.skip(i).take(_perUnit).toList(),
                  color: course.color,
                ),
              if (i > 0)
                _Connector(
                  from: offset(i - 1),
                  to: offset(i),
                  done: stops[i - 1].done,
                ),
              Align(
                alignment: Alignment(offset(i), 0),
                child: KeyedSubtree(
                  key: i == here ? _here : null,
                  child: _Node(stop: stops[i], color: course.color),
                ),
              ),
            ],
            const SizedBox(height: 18),
            Image.asset(AppColors.logo, height: 84),
            const Icon(Icons.flag_rounded, color: AppColors.pink, size: 32),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: cardDecoration(context),
              child: Text(
                tr(context, 'ยอดเขา ${course.name}', '${course.name} summit'),
                style: TextStyle(color: context.colors.muted),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

/// A signpost where a unit of five lessons begins.
class _UnitSign extends StatelessWidget {
  const _UnitSign({
    required this.number,
    required this.stops,
    required this.color,
  });

  final int number;
  final List<_Stop> stops;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final done = stops.where((s) => s.done).length;
    final all = done == stops.length;
    return Container(
      width: 220,
      margin: const EdgeInsets.symmetric(vertical: 14),
      padding: const EdgeInsets.all(12),
      decoration: cardDecoration(context, border: color),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                all ? Icons.emoji_events_rounded : Icons.flag_rounded,
                size: 20,
                color: all ? AppColors.yellow : color,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tr(context, 'หน่วยที่ $number', 'Unit $number'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                '${(done * 100 / stops.length).round()}%',
                style: TextStyle(color: context.colors.muted, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: done / stops.length,
              minHeight: 5,
              color: all ? AppColors.green : color,
              backgroundColor: context.colors.surfaceHigh,
            ),
          ),
        ],
      ),
    );
  }
}

class _Stop {
  const _Stop({
    required this.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.done,
    required this.unlocked,
    required this.current,
    required this.locked,
    required this.page,
  });

  final Key key;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool done;
  final bool unlocked;
  final bool current;

  /// Message shown when tapped while locked.
  final String locked;
  final Widget Function() page;
}

class _Node extends StatefulWidget {
  const _Node({required this.stop, required this.color});

  final _Stop stop;
  final Color color;

  @override
  State<_Node> createState() => _NodeState();
}

class _NodeState extends State<_Node> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final stop = widget.stop;
    final color = widget.color;
    final colors = context.colors;
    final fill = stop.done
        ? AppColors.green
        : stop.unlocked
        ? color
        : colors.surfaceHigh;
    return InkWell(
      key: stop.key,
      borderRadius: BorderRadius.circular(18),
      // The stop sinks a little under the finger.
      onHighlightChanged: (down) => setState(() => _down = down),
      onTap: () {
        if (!stop.unlocked) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(stop.locked)));
          return;
        }
        Navigator.of(context).push(SmoothPageRoute(stop.page()));
      },
      child: AnimatedScale(
        scale: _down ? .93 : 1,
        duration: const Duration(milliseconds: 90),
        child: SizedBox(
          width: 170,
          child: Column(
            children: [
              // The razybot logo marks where the learner is.
              // It drops in once, to catch the eye.
              if (stop.current)
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: -18, end: 0),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.bounceOut,
                  builder: (context, y, child) =>
                      Transform.translate(offset: Offset(0, y), child: child),
                  child: Image.asset(AppColors.logo, height: 54),
                ),
              Container(
                width: 70,
                height: 66,
                decoration: BoxDecoration(
                  color: fill,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: stop.current ? colors.text : colors.background,
                    width: 3,
                  ),
                ),
                child: Icon(
                  stop.done
                      ? Icons.check_rounded
                      : stop.unlocked
                      ? stop.icon
                      : Icons.lock_rounded,
                  color: stop.done || stop.unlocked
                      ? Colors.white
                      : colors.muted,
                  size: 32,
                ),
              ),
              const SizedBox(height: 13),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: cardDecoration(
                  context,
                  border: stop.current ? color : null,
                ),
                child: Column(
                  children: [
                    Text(
                      stop.title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colors.text,
                        fontSize: 13,
                        height: 1.35,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      stop.subtitle,
                      style: TextStyle(
                        color: colors.muted,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Floating isometric islands beside the trail. They take turns being a green
/// mountain, a snowy range and a desert.
class _MountainPainter extends CustomPainter {
  const _MountainPainter(this.color, this.background, {required this.night});

  final Color color;
  final Color background;

  /// Dark theme: every sky is deeper.
  final bool night;

  /// The sky behind each island changes with the map: a bright day over the
  /// mountains, night over the snow, dusk over the desert.
  void _sky(Canvas canvas, Size size) {
    final zones = night
        ? const [Color(0xFF1B3240), Color(0xFF080C22), Color(0xFF3A2618)]
        : const [Color(0xFFD6EFFF), Color(0xFF34436B), Color(0xFFFFD9AE)];
    final colors = <Color>[background];
    final stops = <double>[0];
    var i = 0;
    for (var y = 150.0; y < size.height - 90; y += 300) {
      colors.addAll([zones[i % 3], zones[i % 3]]);
      stops.addAll([(y - 90) / size.height, (y + 90) / size.height]);
      i++;
    }
    colors.add(background);
    stops.add(1);
    // Reaches past the list padding to the edges of the screen.
    final area = Rect.fromLTRB(-24, 0, size.width + 24, size.height);
    canvas.drawRect(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
          stops: stops,
        ).createShader(area),
    );

    // Stars and a moon over the snow.
    final star = Paint()..color = Colors.white.withValues(alpha: .8);
    for (var y = 450.0; y < size.height - 90; y += 900) {
      for (var n = 0; n < 24; n++) {
        canvas.drawCircle(
          Offset((n * 97 % 101) / 101 * size.width, y - 100 + (n * 53 % 200)),
          n % 4 == 0 ? 2.2 : 1.2,
          star,
        );
      }
      canvas.drawCircle(
        Offset(size.width * .12, y - 75),
        16,
        Paint()..color = const Color(0xFFF4F0D0),
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    _sky(canvas, size);
    final w = size.width;
    var left = true;
    var variant = 0;
    for (var y = 150.0; y < size.height - 90; y += 300) {
      _island(canvas, Offset(left ? w * .17 : w * .83, y), w * .25, variant);
      left = !left;
      variant++;
    }
  }

  /// [c] is the middle of the island's top; [r] is half its width.
  void _island(Canvas canvas, Offset c, double r, int variant) {
    // Mixed into the background so the trail stays readable.
    Color soft(Color base, [Color toward = Colors.black, double amount = 0]) =>
        Color.lerp(background, Color.lerp(base, toward, amount), .7)!;
    Offset at(double x, double y) => c.translate(x * r, y * r);
    void shape(List<Offset> points, Color fill) => canvas.drawPath(
      Path()..addPolygon(points, true),
      Paint()
        ..color = fill
        ..isAntiAlias = true,
    );

    // 0 = green mountain, 1 = snow, 2 = desert.
    final scene = variant % 3;
    final grass = const [
      Color(0xFF5BBF8A),
      Color(0xFFE6F0FA),
      Color(0xFFE8C468),
    ][scene];
    final soil = const [
      Color(0xFF9A7B6A),
      Color(0xFF7F95B3),
      Color(0xFFB98550),
    ][scene];
    final rock = const [null, Color(0xFF7FA6D6), Color(0xFFC9784B)][scene];

    canvas.drawOval(
      Rect.fromCenter(center: at(0, .98), width: r * 1.3, height: r * .22),
      Paint()
        ..color = Colors.black.withValues(alpha: .08)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // Underside tapering to a point, then the grass slab.
    shape([at(-1, .1), at(0, .6), at(-.05, .88), at(-.55, .52)], soft(soil));
    shape([
      at(0, .6),
      at(1, .1),
      at(.5, .54),
      at(-.05, .88),
    ], soft(soil, Colors.black, .28));
    shape([
      at(-1, 0),
      at(0, .5),
      at(0, .62),
      at(-1, .12),
    ], soft(grass, Colors.black, .12));
    shape([
      at(0, .5),
      at(1, 0),
      at(1, .12),
      at(0, .62),
    ], soft(grass, Colors.black, .32));
    shape([
      at(-1, 0),
      at(0, -.5),
      at(1, 0),
      at(0, .5),
    ], soft(grass, Colors.white, .18));

    void peak(double x, double base, double half, double height) {
      final top = at(x, base - height);
      final west = at(x - half, base);
      final south = at(x + half * .08, base + half * .34);
      final east = at(x + half, base);
      final stone = rock ?? color;
      shape([top, west, south], soft(stone, Colors.white, .12));
      shape([top, south, east], soft(stone, Colors.black, .22));
      // Desert rock has no snow cap.
      if (scene == 2) return;

      // Jagged snow that follows both faces.
      Offset down(Offset to, double t) => Offset.lerp(top, to, t)!;
      shape([
        top,
        down(west, .36),
        down(Offset.lerp(west, south, .45)!, .27),
        down(south, .42),
      ], soft(Colors.white));
      shape([
        top,
        down(south, .42),
        down(Offset.lerp(south, east, .5)!, .26),
        down(east, .35),
      ], soft(const Color(0xFFD5DDF2)));
    }

    final mirror = variant.isOdd ? -1.0 : 1.0;
    if (scene == 2) {
      // Dunes: two soft sand mounds, and a flat-topped mesa.
      final dune = soft(grass, Colors.white, .1);
      final shade = soft(grass, Colors.black, .22);
      shape([at(-.9, .04), at(-.45, -.3), at(.05, .06), at(-.4, .22)], dune);
      shape([at(-.45, -.3), at(.05, .06), at(-.4, .22)], shade);
      peak(.38 * mirror, .02, .34, .5);
    } else {
      peak(-.34 * mirror, -.04, .4, .72);
      peak(.18 * mirror, .02, .56, 1.12);
    }

    void cactus(double x, double y, double s) {
      final body = Paint()..color = soft(const Color(0xFF4C9A5F));
      final dark = Paint()
        ..color = soft(const Color(0xFF4C9A5F), Colors.black, .3);
      RRect bar(double cx, double top, double bottom, double half) =>
          RRect.fromRectAndRadius(
            Rect.fromPoints(at(cx - half, top), at(cx + half, bottom)),
            Radius.circular(r * half),
          );
      canvas.drawRRect(bar(x, y - s * .9, y + s * .1, .045 * s * 3), body);
      canvas.drawRRect(
        bar(x - s * .32, y - s * .62, y - s * .3, .03 * s * 3),
        body,
      );
      canvas.drawRRect(
        bar(x + s * .32, y - s * .5, y - s * .2, .03 * s * 3),
        dark,
      );
      shape([
        at(x - s * .3, y - s * .34),
        at(x - s * .3, y - s * .28),
        at(x, y - s * .28),
        at(x, y - s * .34),
      ], body.color);
      shape([
        at(x, y - s * .24),
        at(x, y - s * .18),
        at(x + s * .3, y - s * .18),
        at(x + s * .3, y - s * .24),
      ], dark.color);
    }

    void tree(double x, double y, double s) {
      if (scene == 2) return cactus(x, y, s);
      final needles = scene == 1 ? const Color(0xFF3E8E6A) : grass;
      shape([
        at(x - .016, y),
        at(x + .016, y),
        at(x + .016, y + s * .3),
        at(x - .016, y + s * .3),
      ], soft(soil, Colors.black, .2));
      for (var i = 0; i < 2; i++) {
        final base = y - i * s * .38;
        final wide = s * (.42 - i * .1);
        final tip = at(x, base - s * .7);
        shape([tip, at(x - wide, base), at(x, base + s * .1)], soft(needles));
        shape([
          tip,
          at(x, base + s * .1),
          at(x + wide, base),
        ], soft(needles, Colors.black, .35));
      }
      if (scene == 1) {
        // A cap of snow on the top tier.
        final tip = at(x, y - s * 1.08 + s * .1);
        shape([
          tip,
          at(x - s * .16, y - s * .78),
          at(x, y - s * .74),
          at(x + s * .16, y - s * .78),
        ], soft(Colors.white));
      }
    }

    tree(-.62 * mirror, .06, .24);
    tree(-.38 * mirror, .2, .3);
    tree(.66 * mirror, .08, .22);

    final x = -.62 * mirror;
    if (scene == 2) {
      // The desert sun, with a soft glow.
      canvas.drawCircle(
        at(x + .1, -.74),
        r * .2,
        Paint()
          ..color = soft(
            const Color(0xFFFFD54F),
            Colors.white,
            .2,
          ).withValues(alpha: .5),
      );
      canvas.drawCircle(
        at(x + .1, -.74),
        r * .13,
        Paint()..color = soft(const Color(0xFFFFB300)),
      );
      return;
    }
    if (scene == 1) {
      // Falling snowflakes.
      final flake = Paint()..color = soft(Colors.white);
      for (final f in const [
        (-.7, -.9),
        (-.45, -.7),
        (-.2, -.95),
        (.05, -.78),
        (.3, -.92),
        (.55, -.7),
        (.8, -.88),
      ]) {
        canvas.drawCircle(at(f.$1 * mirror, f.$2), r * .035, flake);
      }
      return;
    }
    // A small cloud drifting past the summit.
    final cloud = Paint()..color = soft(Colors.white);
    canvas.drawCircle(at(x, -.78), r * .1, cloud);
    canvas.drawCircle(at(x + .13, -.83), r * .13, cloud);
    canvas.drawCircle(at(x + .27, -.77), r * .09, cloud);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromPoints(at(x - .1, -.8), at(x + .36, -.68)),
        Radius.circular(r * .06),
      ),
      cloud,
    );
  }

  @override
  bool shouldRepaint(_MountainPainter old) =>
      old.color != color || old.background != background || old.night != night;
}

/// Dotted trail between two stops.
class _Connector extends StatelessWidget {
  const _Connector({required this.from, required this.to, required this.done});

  final double from;
  final double to;
  final bool done;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 34,
    child: CustomPaint(
      painter: _ConnectorPainter(
        from,
        to,
        done ? AppColors.green : context.colors.muted,
        context.colors.surface,
      ),
    ),
  );
}

class _ConnectorPainter extends CustomPainter {
  const _ConnectorPainter(this.from, this.to, this.color, this.halo);

  final double from;
  final double to;
  final Color color;

  /// Ring that keeps the dots visible on both bright and dark sky.
  final Color halo;

  @override
  void paint(Canvas canvas, Size size) {
    // Same mapping Align uses for a 170-wide node.
    double x(double a) => size.width / 2 + a * (size.width - 170) / 2;
    final path = Path()
      ..moveTo(x(from), 0)
      ..cubicTo(
        x(from),
        size.height * .6,
        x(to),
        size.height * .4,
        x(to),
        size.height,
      );
    final paint = Paint()..color = color;
    for (final metric in path.computeMetrics()) {
      for (var d = 4.0; d < metric.length; d += 12) {
        final at = metric.getTangentForOffset(d)!.position;
        canvas.drawCircle(at, 5, Paint()..color = halo);
        canvas.drawCircle(at, 3.5, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_ConnectorPainter old) =>
      old.from != from ||
      old.to != to ||
      old.color != color ||
      old.halo != halo;
}
