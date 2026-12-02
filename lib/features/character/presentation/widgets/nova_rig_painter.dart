import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design_system/theme/app_theme.dart';
import '../../data/nova_rig_assets.dart';
import '../../domain/nova_motion.dart';
import '../../domain/character_state.dart';

/// A layered 2.5D puppet: independently articulated raster bones and live facial geometry.
class NovaRigPainter extends CustomPainter {
  NovaRigPainter({
    required this.assets,
    required this.pose,
    required this.face,
    required this.cycle,
    required this.burst,
    required this.motion,
    required this.floating,
    required this.energy,
    required this.amplitude,
    required this.outfit,
    required this.gaze,
    this.mood = NovaMood.idle,
    this.suitColor = AppColors.primary,
    this.suitTint = 0,
  });
  final NovaRigAssets assets;
  final NovaRigPose pose;
  final NovaFacePose face;
  final double cycle, burst, energy, amplitude;
  final bool motion, floating;
  final String outfit;
  final Offset gaze;
  final NovaMood mood;
  final Color suitColor;
  final double suitTint;
  final Paint _paint = Paint()
    ..isAntiAlias = true
    ..filterQuality = FilterQuality.medium;
  Color get accent => outfit == 'Aurora'
      ? AppColors.cyan
      : outfit == 'Stardust'
      ? AppColors.gold
      : AppColors.primary;
  // Hue rotation preserves source alpha and neutral suit materials. BlendMode.hue
  // fills transparent atlas corners and must not be used as an image filter.
  late final ColorFilter? _suitFilter = suitTint <= .001 ? null : _hueFilter();
  ColorFilter _hueFilter() {
    final angle =
        (HSLColor.fromColor(suitColor).hue -
            HSLColor.fromColor(AppColors.primary).hue) *
        math.pi /
        180;
    final c = math.cos(angle), s = math.sin(angle), t = suitTint.clamp(0, 1);
    final rotation = [
      .213 + .787 * c - .213 * s,
      .715 - .715 * c - .715 * s,
      .072 - .072 * c + .928 * s,
      .213 - .213 * c + .143 * s,
      .715 + .285 * c + .140 * s,
      .072 - .072 * c - .283 * s,
      .213 - .213 * c - .787 * s,
      .715 - .715 * c + .715 * s,
      .072 + .928 * c + .072 * s,
    ];
    return ColorFilter.matrix([
      for (var row = 0; row < 3; row++) ...[
        for (var col = 0; col < 3; col++)
          (row == col ? 1.0 : 0.0) * (1 - t) + rotation[row * 3 + col] * t,
        0,
        0,
      ],
      0,
      0,
      0,
      1,
      0,
    ]);
  }

  void sprite(Canvas c, String name, Rect target, {bool tint = true}) {
    _paint.color = Colors.white;
    _paint.colorFilter = tint && name != 'helmet' ? _suitFilter : null;
    c.drawImageRect(
      name == 'helmet' ? assets.helmet : assets.atlas,
      assets.parts[name]!,
      target,
      _paint,
    );
    _paint.colorFilter = null;
  }

  void oval(Canvas c, Rect rect, List<Color> colors) {
    _paint.color = Colors.white;
    _paint.shader = RadialGradient(
      center: const Alignment(-.3, -.4),
      colors: colors,
    ).createShader(rect);
    c.drawOval(rect, _paint);
    _paint.shader = null;
  }

  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.scale(size.width / 320, size.height / 360);
    final phase = cycle * math.pi * 2;
    final calm = mood == NovaMood.sleeping
        ? .2
        : mood == NovaMood.tired
        ? .4
        : 1.0;
    final floatY = floating && motion
        ? math.sin(phase) * amplitude * calm
        : 0.0;
    // The ground stays still; shadow follows hover height and energy softly.
    _paint.color = accent.withValues(alpha: .13);
    _paint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 9);
    c.drawOval(
      Rect.fromCenter(
        center: const Offset(160, 346),
        width: 94 - floatY,
        height: 12,
      ),
      _paint,
    );
    _paint.maskFilter = null;
    c.save();
    c.translate(160, 195 + floatY + pose.y);
    c.rotate(pose.lean);
    c.scale(1 + (motion ? math.sin(phase) * .006 * calm : 0));
    c.translate(-160, -195);
    sprite(c, 'backpack', const Rect.fromLTWH(109, 159, 102, 91));
    // Articulated legs, with overlapping joints rather than a flattened full-body picture.
    for (final left in [true, false]) {
      c.save();
      c.translate(left ? 137 : 183, 241);
      c.rotate(left ? pose.leftLeg : pose.rightLeg);
      sprite(
        c,
        left ? 'thighLeft' : 'thighRight',
        const Rect.fromLTWH(-18, -4, 36, 53),
      );
      c.translate(0, 43);
      c.rotate(left ? pose.leftKnee : pose.rightKnee);
      sprite(
        c,
        left ? 'bootLeft' : 'bootRight',
        const Rect.fromLTWH(-22, -5, 44, 65),
      );
      c.restore();
    }
    sprite(c, 'hips', const Rect.fromLTWH(114, 224, 92, 43));
    _arms(c, phase, upper: true);
    sprite(c, 'torso', const Rect.fromLTWH(113, 148, 94, 101));
    if (suitTint > .001) {
      // Keep the complete cyan core and violet bezel in the master palette.
      c.save();
      c.clipPath(Path()..addOval(const Rect.fromLTWH(141.5, 179.5, 38, 38)));
      sprite(c, 'torso', const Rect.fromLTWH(113, 148, 94, 101), tint: false);
      c.restore();
    }
    // Retain the cyan energy-core identity when an unlocked suit changes hue.
    oval(c, const Rect.fromLTWH(149, 187, 23, 23), [
      Color.lerp(const Color(0xFF4BA8C5), const Color(0xFFE5FFFF), energy)!,
      Color.lerp(const Color(0xFF247A9B), AppColors.cyan, energy)!,
      const Color(0xFF19B7DE),
    ]);
    final glow =
        (.08 + energy * .22) * (motion ? 1 + math.sin(phase * 2) * .12 : 1);
    oval(c, const Rect.fromLTWH(137, 175, 47, 47), [
      AppColors.cyan.withValues(alpha: glow),
      AppColors.cyan.withValues(alpha: 0),
    ]);
    sprite(c, 'collar', const Rect.fromLTWH(131, 145, 58, 23));
    c.save();
    c.translate(160, 157);
    c.rotate(pose.head);
    c.translate(-160, -157);
    const head = Rect.fromLTWH(52, 1, 216, 181);
    sprite(c, 'helmet', head, tint: false);
    _drawFace(c, head, phase);
    if (mood == NovaMood.thinking) {
      for (var i = 0; i < 3; i++) {
        _paint.color = AppColors.cyan.withValues(alpha: .25 + i * .15);
        c.drawCircle(
          Offset(
            263 + i * 9,
            48 - i * 11 - (motion ? math.sin(phase * 2) * 2 : 0),
          ),
          2.5 + i,
          _paint,
        );
      }
    }
    c.restore();
    _arms(c, phase, upper: false);
    if (pose.desk > .02) _desk(c, pose.desk.clamp(0, 1), phase);
    c.restore();
    if (motion && burst > 0 && burst < 1) _particles(c);
    c.restore();
  }

  // Shoulders sit behind the suit; forearms and hands cross in front.
  void _arms(Canvas c, double phase, {required bool upper}) {
    // Upper arm, forearm and wrist all rotate independently.
    for (final left in [true, false]) {
      c.save();
      c.translate(left ? 113 : 207, 173);
      c.rotate(left ? pose.leftArm : pose.rightArm);
      if (upper) {
        sprite(
          c,
          left ? 'upperArmLeft' : 'upperArmRight',
          const Rect.fromLTWH(-14, -5, 28, 45),
        );
        c.restore();
        continue;
      }
      c.translate(0, 34);
      c.rotate(left ? pose.leftElbow : pose.rightElbow);
      sprite(
        c,
        left ? 'forearmLeft' : 'forearmRight',
        const Rect.fromLTWH(-12, -5, 24, 39),
      );
      c.translate(0, 27);
      c.rotate(
        (motion && pose.openHand > .5 ? math.sin(phase * 3) * .12 : 0) *
            (left ? 1 : -1),
      );
      sprite(
        c,
        pose.openHand > .5
            ? (left ? 'palmLeft' : 'palmRight')
            : (left ? 'gloveLeft' : 'gloveRight'),
        Rect.fromLTWH(
          pose.openHand > .5 ? -14 : -12,
          -4,
          pose.openHand > .5 ? 28 : 24,
          31,
        ),
      );
      c.restore();
    }
  }

  void _drawFace(Canvas c, Rect head, double phase) {
    final blink = motion && cycle > .81 && cycle < .85
        ? 1 - math.sin((cycle - .81) / .04 * math.pi)
        : 1.0;
    final openness = (face.openness * blink).clamp(.02, 1.12);
    final eyeY = head.top + head.height * .555;
    final eyeH = head.height * .27, eyeW = head.width * .145;
    final look = Offset(
      face.gazeX + gaze.dx * .55 + (motion ? math.sin(phase) * .10 : 0),
      face.gazeY + gaze.dy * .45,
    );
    for (final left in [true, false]) {
      final x = head.left + head.width * (left ? .35 : .65);
      final eye = Rect.fromCenter(
        center: Offset(x, eyeY),
        width: eyeW,
        height: eyeH,
      );
      _paint.color = AppColors.cyan.withValues(
        alpha: .23 * openness.clamp(0, 1),
      );
      _paint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      c.drawOval(eye.deflate(2), _paint);
      _paint.maskFilter = null;
      c.save();
      c.clipPath(Path()..addOval(eye));
      c.clipRect(
        Rect.fromLTRB(
          eye.left,
          eye.top + eyeH * (1 - openness).clamp(0, 1),
          eye.right,
          eye.bottom,
        ),
      );
      _paint.color = Colors.white;
      _paint.shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: const [Color(0xFF77FFFF), Color(0xFF2BE5F6), Color(0xFF1FBCD9)],
      ).createShader(eye);
      c.drawOval(eye, _paint);
      _paint.shader = null;
      final pupil = Rect.fromCenter(
        center: Offset(x + look.dx * 5, eyeY + look.dy * 5 - 1),
        width: eyeW * .64,
        height: eyeH * .83,
      );
      oval(c, pupil, const [
        Color(0xFF113D65),
        Color(0xFF082940),
        Color(0xFF031A30),
      ]);
      _paint.color = Colors.white;
      c.drawCircle(
        Offset(pupil.center.dx + eyeW * .13, pupil.top + eyeH * .20),
        eyeW * .15,
        _paint,
      );
      _paint.color = AppColors.cyan.withValues(alpha: .45);
      c.drawCircle(
        Offset(pupil.center.dx - eyeW * .13, pupil.bottom - eyeH * .15),
        eyeW * .07,
        _paint,
      );
      c.restore();
      if (openness < .15) {
        _paint
          ..color = AppColors.cyan
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round;
        c.drawArc(
          Rect.fromCenter(
            center: Offset(x, eyeY + 2),
            width: eyeW * .8,
            height: 10,
          ),
          .1,
          math.pi - .2,
          false,
          _paint,
        );
        _paint.style = PaintingStyle.fill;
      }
      final browY = eye.top - 11 + face.brow * 3;
      final inner = face.brow * (left ? 6 : -6);
      final brow = Path()
        ..moveTo(x - 12, browY + inner)
        ..quadraticBezierTo(
          x,
          browY - 8 - face.brow * 2,
          x + 12,
          browY - inner,
        );
      _paint
        ..color = AppColors.cyan
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      c.drawPath(brow, _paint);
      _paint.style = PaintingStyle.fill;
    }
    final mouth = Offset(head.center.dx, head.top + head.height * .79);
    final opening = face.mouthOpen.clamp(0, 1);
    _paint
      ..color = AppColors.cyan
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.1
      ..strokeCap = StrokeCap.round;
    if (opening < .1) {
      c.drawPath(
        Path()
          ..moveTo(mouth.dx - 12, mouth.dy)
          ..quadraticBezierTo(
            mouth.dx,
            mouth.dy + 10 * face.smile,
            mouth.dx + 12,
            mouth.dy,
          ),
        _paint,
      );
    } else {
      _paint.style = PaintingStyle.fill;
      final round = face.roundMouth.clamp(0, 1);
      final w = 26.0 - 14 * round, h = 6.0 + 14 * opening;
      if (round > .5) {
        _paint.style = PaintingStyle.stroke;
        c.drawOval(Rect.fromCenter(center: mouth, width: w, height: h), _paint);
      } else {
        c.drawPath(
          Path()
            ..moveTo(mouth.dx - w / 2, mouth.dy - 3)
            ..quadraticBezierTo(
              mouth.dx,
              mouth.dy - 6,
              mouth.dx + w / 2,
              mouth.dy - 3,
            )
            ..quadraticBezierTo(
              mouth.dx + w / 2,
              mouth.dy + h,
              mouth.dx,
              mouth.dy + h,
            )
            ..quadraticBezierTo(
              mouth.dx - w / 2,
              mouth.dy + h,
              mouth.dx - w / 2,
              mouth.dy - 3,
            ),
          _paint,
        );
      }
    }
    _paint.style = PaintingStyle.fill;
    // A restrained lens glint makes the live facial shapes sit beneath glass.
    _paint.color = Colors.white.withValues(alpha: .05);
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(head.left + 48, head.top + 49, 38, 4),
        const Radius.circular(3),
      ),
      _paint,
    );
  }

  void _desk(Canvas c, double opacity, double phase) {
    c.saveLayer(
      const Rect.fromLTWH(64, 217, 192, 93),
      Paint()..color = Colors.white.withValues(alpha: opacity),
    );
    final top = Path()
      ..moveTo(70, 233)
      ..lineTo(239, 233)
      ..lineTo(252, 247)
      ..lineTo(59, 247)
      ..close();
    _paint.color = const Color(0xFF163C52).withValues(alpha: .92);
    c.drawPath(top, _paint);
    _paint
      ..color = AppColors.cyan.withValues(alpha: .75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    c.drawPath(top, _paint);
    _paint.style = PaintingStyle.fill;
    for (var row = 0; row < 3; row++) {
      for (var col = 0; col < 12; col++) {
        _paint.color = AppColors.cyan.withValues(
          alpha: motion && ((phase * 6).floor() + row + col) % 13 == 0
              ? .9
              : .20,
        );
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(82 + col * 11, 235 + row * 3.0, 7, 1.6),
            const Radius.circular(.7),
          ),
          _paint,
        );
      }
    }
    _paint.color = AppColors.primary.withValues(alpha: .22);
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(76, 248, 5, 53),
        const Radius.circular(2),
      ),
      _paint,
    );
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(233, 248, 5, 53),
        const Radius.circular(2),
      ),
      _paint,
    );
    c.restore();
  }

  void _particles(Canvas c) {
    final opacity = math.pow(1 - burst, 1.4).toDouble();
    for (var i = 0; i < 24; i++) {
      final angle = i * 2.399963;
      final distance = 50 + burst * (55 + i % 5 * 9);
      final x = 160 + math.cos(angle) * distance;
      final y = 170 + math.sin(angle) * distance + 45 * burst * burst;
      _paint.color = [
        AppColors.cyan,
        AppColors.gold,
        AppColors.pink,
        AppColors.secondary,
      ][i % 4].withValues(alpha: opacity);
      c.save();
      c.translate(x, y);
      c.rotate(angle + burst * 4);
      if (i % 3 == 0) {
        final star = Path()
          ..moveTo(0, -4)
          ..lineTo(1.2, -1.2)
          ..lineTo(4, 0)
          ..lineTo(1.2, 1.2)
          ..lineTo(0, 4)
          ..lineTo(-1.2, 1.2)
          ..lineTo(-4, 0)
          ..lineTo(-1.2, -1.2)
          ..close();
        c.drawPath(star, _paint);
      } else {
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-1.5, -3, 3, 6),
            const Radius.circular(1),
          ),
          _paint,
        );
      }
      c.restore();
    }
  }

  @override
  bool shouldRepaint(covariant NovaRigPainter old) =>
      old.pose != pose ||
      old.face != face ||
      old.cycle != cycle ||
      old.burst != burst ||
      old.outfit != outfit ||
      old.energy != energy ||
      old.suitTint != suitTint ||
      old.suitColor != suitColor ||
      old.mood != mood ||
      old.gaze != gaze ||
      old.motion != motion ||
      old.floating != floating ||
      old.amplitude != amplitude ||
      old.assets != assets;
}
