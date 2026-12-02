import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../design_system/theme/app_theme.dart';
import '../core/cosmic_world.dart';
import 'motion/motion_loop.dart';
import 'motion/motion_tokens.dart';
export '../design_system/theme/app_theme.dart';
export '../features/character/presentation/widgets/nova_character.dart';

const purple = AppColors.primary;
const cyan = AppColors.cyan;
const muted = AppColors.textSecondary;
const panel = AppColors.surface;

class CosmicBackground extends StatefulWidget {
  const CosmicBackground({
    super.key,
    required this.child,
    this.theme = 'Nebula',
    this.quiet = false,
  });
  final Widget child;
  final String theme;
  final bool quiet;
  @override
  State<CosmicBackground> createState() => _CosmicBackgroundState();
}

class _CosmicBackgroundState extends State<CosmicBackground> {
  Offset _pointer = Offset.zero;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final reduced = MediaQuery.disableAnimationsOf(context);
      return MouseRegion(
        onHover: reduced
            ? null
            : (event) => setState(
                () => _pointer = Offset(
                  (event.localPosition.dx / bounds.maxWidth - .5).clamp(
                    -.5,
                    .5,
                  ),
                  (event.localPosition.dy / bounds.maxHeight - .5).clamp(
                    -.5,
                    .5,
                  ),
                ),
              ),
        onExit: (_) => setState(() => _pointer = Offset.zero),
        child: AnimatedContainer(
          duration: reduced ? Duration.zero : MotionTokens.world,
          curve: MotionTokens.curve,
          decoration: BoxDecoration(
            gradient: Theme.of(context).brightness == Brightness.light
                ? NovaTheme.of(context).space
                : RadialGradient(
                    center: const Alignment(.5, -.7),
                    radius: 1.4,
                    colors: [
                      Color(
                        (CosmicWorld.named(widget.theme) ??
                                CosmicWorld.all.first)
                            .sky,
                      ),
                      NovaTheme.of(context).background,
                    ],
                  ),
          ),
          child: MotionLoop(
            duration: MotionTokens.ambient,
            child: widget.child,
            builder: (context, phase, child) => Stack(
              fit: StackFit.expand,
              children: [
                Positioned.fill(
                  child: IgnorePointer(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: CosmicEnvironmentPainter(
                          phase: phase,
                          pointer: reduced ? Offset.zero : _pointer,
                          theme: widget.theme,
                          quiet: widget.quiet,
                          light:
                              Theme.of(context).brightness == Brightness.light,
                          shootingStars: !reduced && !widget.quiet,
                        ),
                      ),
                    ),
                  ),
                ),
                child!,
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Fixed bounded geometry; only a lightweight paint layer advances each frame.
class CosmicEnvironmentPainter extends CustomPainter {
  CosmicEnvironmentPainter({
    required this.phase,
    required this.pointer,
    required this.theme,
    required this.quiet,
    required this.light,
    required this.shootingStars,
  });
  final double phase;
  final Offset pointer;
  final String theme;
  final bool quiet, light, shootingStars;
  static final _stars = List.generate(90, (i) {
    final r = math.Random(i * 71 + 18);
    return (
      x: r.nextDouble(),
      y: r.nextDouble(),
      radius: .4 + r.nextDouble(),
      depth: .3 + r.nextDouble() * .7,
      seed: r.nextDouble() * math.pi * 2,
    );
  });
  @override
  void paint(Canvas c, Size size) {
    final p = Paint();
    final angle = phase * math.pi * 2;
    final accent = Color(
      (CosmicWorld.named(theme) ?? CosmicWorld.all.first).color,
    );
    final calm = quiet ? .4 : 1.0;
    for (var i = 0; i < 2; i++) {
      final rect = Rect.fromCircle(
        center: Offset(
          size.width * (i == 0 ? .15 : .85) + math.sin(angle) * 10,
          size.height * (i == 0 ? .3 : .7),
        ),
        radius: size.shortestSide * .65,
      );
      p.shader = RadialGradient(
        colors: [
          accent.withValues(
            alpha: (light ? .035 : .06) * calm * (1 + math.sin(angle + i) * .2),
          ),
          accent.withValues(alpha: 0),
        ],
      ).createShader(rect);
      c.drawOval(rect, p);
    }
    p.shader = null;
    for (final star in _stars) {
      final drift = phase * (.025 + star.depth * .025) * calm;
      final x =
          ((star.x + drift) % 1) * size.width +
          pointer.dx * 12 * star.depth * calm;
      final y =
          ((star.y + drift * .35) % 1) * size.height +
          pointer.dy * 12 * star.depth * calm;
      p.color = (light ? accent : Colors.white).withValues(
        alpha:
            (.09 + star.depth * .2 + math.sin(angle * 2 + star.seed) * .035) *
            calm,
      );
      c.drawCircle(Offset(x, y), star.radius, p);
    }
    if (shootingStars && phase > .72 && phase < .75) {
      final t = (phase - .72) / .03;
      final end = Offset(
        size.width * (.08 + t * .7),
        size.height * (.10 + t * .15),
      );
      final tail = end - const Offset(65, 22);
      p
        ..strokeWidth = 1.3
        ..strokeCap = StrokeCap.round;
      p.shader = LinearGradient(
        colors: [
          accent.withValues(alpha: 0),
          Colors.white.withValues(alpha: math.sin(t * math.pi) * .65),
        ],
      ).createShader(Rect.fromPoints(tail, end));
      c.drawLine(tail, end, p);
      p.shader = null;
    }
  }

  @override
  bool shouldRepaint(CosmicEnvironmentPainter old) =>
      old.phase != phase ||
      old.pointer != pointer ||
      old.theme != theme ||
      old.quiet != quiet ||
      old.light != light ||
      old.shootingStars != shootingStars;
}

class Planet extends StatelessWidget {
  const Planet({
    super.key,
    this.size = 100,
    this.color = purple,
    this.rings = true,
    this.progress = 0,
    this.selected = false,
    this.surface = PlanetSurface.ringed,
    this.motion,
    this.animate = true,
  });
  final double size;
  final Color color;
  final bool rings, selected;
  final PlanetSurface surface;
  final PlanetMotion? motion;
  final bool animate;
  final double progress;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: size * 1.5,
    height: size,
    child: TweenAnimationBuilder<double>(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : MotionTokens.transition,
      tween: Tween(end: progress.clamp(0, 1)),
      builder: (_, value, _) {
        final profile =
            motion ??
            switch (surface) {
              PlanetSurface.cratered => PlanetMotion.libration,
              PlanetSurface.ocean => PlanetMotion.tide,
              PlanetSurface.volcanic => PlanetMotion.flare,
              PlanetSurface.ice => PlanetMotion.aurora,
              PlanetSurface.banded => PlanetMotion.storm,
              _ => PlanetMotion.orbit,
            };
        return RepaintBoundary(
          child: MotionLoop(
            duration: profile.period,
            enabled: animate,
            builder: (_, phase, _) => CustomPaint(
              painter: _PlanetPainter(
                color,
                rings,
                value,
                selected,
                surface,
                profile,
                phase,
              ),
            ),
          ),
        );
      },
    ),
  );
}

class _PlanetPainter extends CustomPainter {
  _PlanetPainter(
    this.color,
    this.rings,
    this.progress,
    this.selected,
    this.surface,
    this.motion,
    this.phase,
  );
  final Color color;
  final bool rings, selected;
  final PlanetSurface surface;
  final double progress, phase;
  final PlanetMotion motion;
  @override
  void paint(Canvas c, Size s) {
    final turn = phase * math.pi * 2;
    final bob =
        math.sin(turn) * s.height * (motion == PlanetMotion.sway ? .035 : .018);
    final tilt =
        math.sin(turn) *
        (motion == PlanetMotion.libration
            ? .045
            : motion == PlanetMotion.sway
            ? .055
            : .012);
    c.save();
    c.translate(s.width / 2, s.height / 2 + bob);
    c.rotate(tilt);
    c.translate(-s.width / 2, -s.height / 2);

    final rect = Rect.fromCenter(
      center: s.center(Offset.zero),
      width: s.height * .85,
      height: s.height * .85,
    );
    final p = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-.6, -.6),
        colors: [
          Color.lerp(color, Colors.white, .35)!,
          color,
          Color.lerp(color, const Color(0xFF101329), .85)!,
        ],
      ).createShader(rect);
    c.drawOval(rect, p);
    p.shader = null;
    c.save();
    c.clipPath(Path()..addOval(rect));
    final radius = rect.width / 2;
    final center = rect.center;
    if (surface == PlanetSurface.cratered) {
      for (final crater in const [
        (-.4, -.3, .19),
        (.3, -.5, .12),
        (.35, .25, .23),
        (-.35, .5, .11),
        (.02, .08, .10),
      ]) {
        final spot =
            center +
            Offset(
              (crater.$1 + math.sin(turn + crater.$2) * .055) * radius,
              crater.$2 * radius,
            );
        p.color = const Color(0xFF172B49).withValues(alpha: .22);
        c.drawCircle(spot, crater.$3 * radius, p);
        p
          ..style = PaintingStyle.stroke
          ..strokeWidth = radius * .025
          ..color = Colors.white.withValues(alpha: .25);
        c.drawArc(
          Rect.fromCircle(center: spot, radius: crater.$3 * radius),
          .3,
          2.7,
          false,
          p,
        );
        p.style = PaintingStyle.fill;
      }
    } else if (surface == PlanetSurface.ocean) {
      p.color = const Color(0xFF90D7AD).withValues(alpha: .7);
      for (var island = 0; island < 3; island++) {
        final x =
            center.dx +
            (island - 1) * radius * .55 +
            math.sin(turn + island) * radius * .12;
        final y =
            center.dy +
            ((island.isEven ? -.15 : .25) +
                    math.sin(turn * 2 + island) * .025) *
                radius;
        final land = Path()
          ..moveTo(x - radius * .2, y - radius * .2)
          ..quadraticBezierTo(
            x + radius * .15,
            y - radius * .5,
            x + radius * .3,
            y,
          )
          ..quadraticBezierTo(
            x + radius * .15,
            y + radius * .4,
            x - radius * .12,
            y + radius * .25,
          )
          ..close();
        c.drawPath(land, p);
      }
    } else if (surface == PlanetSurface.ice) {
      p
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * .045
        ..color = Colors.white.withValues(
          alpha: .22 + (1 + math.sin(turn)) * .06,
        );
      for (var i = 0; i < 4; i++) {
        final x =
            rect.left + radius * (.4 + i * .45 + math.sin(turn + i) * .025);
        c.drawPath(
          Path()
            ..moveTo(x, rect.top)
            ..lineTo(x + radius * .15, center.dy - radius * .2)
            ..lineTo(x - radius * .13, center.dy + radius * .2)
            ..lineTo(x + radius * .1, rect.bottom),
          p,
        );
      }
      p.style = PaintingStyle.fill;
    } else if (surface == PlanetSurface.banded ||
        surface == PlanetSurface.volcanic) {
      for (var i = 0; i < 7; i++) {
        p
          ..style = PaintingStyle.stroke
          ..strokeWidth = radius * (i.isEven ? .12 : .06)
          ..color =
              (surface == PlanetSurface.volcanic
                      ? const Color(0xFFFFCD83)
                      : Colors.white)
                  .withValues(
                    alpha:
                        (i.isEven ? .22 : .12) +
                        (surface == PlanetSurface.volcanic
                            ? (1 + math.sin(turn * 2 + i)) * .045
                            : 0),
                  );
        final y =
            rect.top +
            radius * (.25 + i * .25 + math.sin(turn + i * .4) * .045);
        c.drawPath(
          Path()
            ..moveTo(rect.left - 5, y)
            ..quadraticBezierTo(
              center.dx,
              y + radius * .25,
              rect.right + 5,
              y - radius * .1,
            ),
          p,
        );
      }
      p.style = PaintingStyle.fill;
    }
    if (motion == PlanetMotion.tide) {
      p
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * .035
        ..color = Colors.white.withValues(alpha: .18);
      final waveY = center.dy + math.sin(turn) * radius * .2;
      c.drawPath(
        Path()
          ..moveTo(rect.left, waveY)
          ..quadraticBezierTo(
            center.dx,
            waveY + math.cos(turn) * radius * .2,
            rect.right,
            waveY,
          ),
        p,
      );
      p.style = PaintingStyle.fill;
    } else if (motion == PlanetMotion.aurora || motion == PlanetMotion.frost) {
      final beam = Rect.fromCenter(
        center: center + Offset(math.sin(turn) * radius * .8, 0),
        width: radius * .7,
        height: radius * 2,
      );
      p.shader = LinearGradient(
        colors: [
          Colors.white.withValues(alpha: 0),
          Colors.white.withValues(
            alpha: motion == PlanetMotion.frost ? .18 : .12,
          ),
          Colors.white.withValues(alpha: 0),
        ],
      ).createShader(beam);
      c.drawOval(rect, p);
      p.shader = null;
    } else if (motion == PlanetMotion.storm) {
      p.color = const Color(0xFFB77B5D).withValues(alpha: .48);
      c.drawOval(
        Rect.fromCenter(
          center: center + Offset(math.sin(turn) * radius * .5, radius * .24),
          width: radius * .38,
          height: radius * .18,
        ),
        p,
      );
    }
    // A soft terminator keeps painted terrain beneath the same dimensional light.
    p.shader = const LinearGradient(
      colors: [Color(0x00FFFFFF), Color(0x00101329), Color(0x88101329)],
      stops: [0, .4, 1],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ).createShader(rect);
    c.drawOval(rect, p);
    p.shader = null;
    c.restore();
    if (progress > 0 || selected) {
      p
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = color.withValues(alpha: selected ? .8 : .45);
      c.drawArc(
        rect.inflate(s.height * .05),
        -math.pi / 2,
        math.pi * 2 * (selected ? math.max(.06, progress) : progress),
        false,
        p,
      );
      p.style = PaintingStyle.fill;
    }
    if (rings &&
        (surface == PlanetSurface.ringed || surface == PlanetSurface.banded)) {
      c.save();
      c.translate(s.width / 2, s.height / 2);
      c.rotate(
        -.3 + math.sin(turn) * (motion == PlanetMotion.sway ? .12 : .045),
      );
      p
        ..color = color.withValues(alpha: .5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s.height * .06;
      c.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: s.width * .95,
          height: s.height * (.32 + math.cos(turn) * .025),
        ),
        p,
      );
      c.restore();
      if (motion == PlanetMotion.orbit || motion == PlanetMotion.sway) {
        final orbit = Offset(
          s.width / 2 + math.cos(turn) * s.width * .46,
          s.height / 2 + math.sin(turn) * s.height * .17,
        );
        p
          ..style = PaintingStyle.fill
          ..color = Color.lerp(color, Colors.white, .5)!;
        c.drawCircle(orbit, s.height * .025, p);
      }
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_PlanetPainter old) =>
      old.color != color ||
      old.rings != rings ||
      old.progress != progress ||
      old.selected != selected ||
      old.surface != surface ||
      old.phase != phase ||
      old.motion != motion;
}
