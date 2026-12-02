import 'dart:math' as math;

import 'character_state.dart';

double _mix(double a, double b, double t) => a + (b - a) * t;

/// Art-directed bone angles (radians), with animation independent of the renderer.
final class NovaRigPose {
  const NovaRigPose({
    this.leftArm = .28,
    this.rightArm = -.28,
    this.leftElbow = .05,
    this.rightElbow = -.05,
    this.leftLeg = .04,
    this.rightLeg = -.04,
    this.leftKnee = 0,
    this.rightKnee = 0,
    this.head = 0,
    this.lean = 0,
    this.y = 0,
    this.desk = 0,
    this.openHand = 0,
  });
  final double leftArm,
      rightArm,
      leftElbow,
      rightElbow,
      leftLeg,
      rightLeg,
      leftKnee,
      rightKnee,
      head,
      lean,
      y,
      desk,
      openHand;
  static double idleLook(double cycle) => cycle > .55 && cycle < .95
      ? math.sin((cycle - .55) / .4 * math.pi * 2)
      : 0;
  factory NovaRigPose.forMood(
    NovaMood mood,
    double cycle, {
    bool lookAround = true,
  }) {
    final p = cycle * math.pi * 2;
    return switch (mood) {
      NovaMood.idle => NovaRigPose(
        head: math.sin(p) * .018 + (lookAround ? idleLook(cycle) * .10 : 0),
        lean: math.sin(p) * .012,
      ),
      NovaMood.happy || NovaMood.encouraging => NovaRigPose(
        rightArm: -2.05,
        rightElbow: -.18 + math.sin(p * 3) * .18,
        head: -.065,
        lean: -.025,
        y: -3,
        openHand: 1,
      ),
      NovaMood.celebrating => NovaRigPose(
        leftArm: 1.85 + math.sin(p * 4) * .08,
        rightArm: -1.85 - math.sin(p * 4) * .08,
        leftElbow: -.15,
        rightElbow: .15,
        leftLeg: .18,
        rightLeg: -.18,
        leftKnee: -.14,
        rightKnee: .14,
        head: math.sin(p * 3) * .025,
        y: -7 - 6 * math.sin(p * 3),
        openHand: 1,
      ),
      NovaMood.thinking => NovaRigPose(
        leftArm: .9,
        leftElbow: -2.5,
        head: .11,
        lean: .018,
      ),
      NovaMood.working => NovaRigPose(
        leftArm: .50,
        rightArm: -.50,
        leftElbow: -1.6 + math.sin(p * 13) * .055,
        rightElbow: 1.6 + math.sin(p * 13 + math.pi) * .055,
        leftLeg: .45,
        rightLeg: -.45,
        leftKnee: -.6,
        rightKnee: .6,
        head: .025 + math.sin(p * 2) * .012,
        y: 6,
        desk: 1,
      ),
      NovaMood.tired => const NovaRigPose(
        leftArm: .8,
        rightArm: -.8,
        leftLeg: -.85,
        rightLeg: .85,
        leftKnee: .7,
        rightKnee: -.7,
        head: .08,
        y: 25,
      ),
      NovaMood.walking => NovaRigPose(
        leftArm: .26 - math.sin(p * 3) * .4,
        rightArm: -.26 + math.sin(p * 3) * .4,
        leftLeg: math.sin(p * 3) * .43,
        rightLeg: -math.sin(p * 3) * .43,
        leftKnee: -math.max(0, math.sin(p * 3)) * .3,
        rightKnee: math.max(0, -math.sin(p * 3)) * .3,
        head: math.sin(p * 3) * .02,
        y: -math.pow(math.sin(p * 3), 2).toDouble() * 3,
      ),
      NovaMood.lookAround => NovaRigPose(
        head: math.sin(p) * .12,
        lean: math.sin(p) * .02,
      ),
      NovaMood.paused => const NovaRigPose(
        leftArm: .4,
        rightArm: -.4,
        head: -.04,
        y: 8,
      ),
      NovaMood.sleeping => const NovaRigPose(
        leftArm: .75,
        rightArm: -.75,
        leftElbow: -1.5,
        rightElbow: 1.5,
        leftLeg: -.65,
        rightLeg: .65,
        leftKnee: 1.25,
        rightKnee: -1.25,
        head: .12,
        y: 24,
      ),
    };
  }
  NovaRigPose lerp(NovaRigPose b, double t) => NovaRigPose(
    leftArm: _mix(leftArm, b.leftArm, t),
    rightArm: _mix(rightArm, b.rightArm, t),
    leftElbow: _mix(leftElbow, b.leftElbow, t),
    rightElbow: _mix(rightElbow, b.rightElbow, t),
    leftLeg: _mix(leftLeg, b.leftLeg, t),
    rightLeg: _mix(rightLeg, b.rightLeg, t),
    leftKnee: _mix(leftKnee, b.leftKnee, t),
    rightKnee: _mix(rightKnee, b.rightKnee, t),
    head: _mix(head, b.head, t),
    lean: _mix(lean, b.lean, t),
    y: _mix(y, b.y, t),
    desk: _mix(desk, b.desk, t),
    openHand: _mix(openHand, b.openHand, t),
  );
}

final class NovaFacePose {
  const NovaFacePose({
    this.openness = 1,
    this.gazeX = 0,
    this.gazeY = 0,
    this.brow = 0,
    this.smile = 1,
    this.mouthOpen = 0,
    this.roundMouth = 0,
  });
  final double openness, gazeX, gazeY, brow, smile, mouthOpen, roundMouth;
  factory NovaFacePose.forMood(NovaMood mood, NovaExpression? expression) =>
      mood == NovaMood.sleeping && expression == null
      ? const NovaFacePose(openness: 0, brow: -.15, smile: .5)
      : mood == NovaMood.paused && expression == null
      ? const NovaFacePose(openness: .88, brow: -.1, smile: .65)
      : NovaFacePose.forExpression(expression ?? expressionForMood(mood));
  static NovaExpression expressionForMood(NovaMood mood) => switch (mood) {
    NovaMood.working => NovaExpression.focused,
    NovaMood.thinking => NovaExpression.thinking,
    NovaMood.tired || NovaMood.sleeping => NovaExpression.sleepy,
    NovaMood.celebrating => NovaExpression.excited,
    _ => NovaExpression.happy,
  };
  factory NovaFacePose.forExpression(NovaExpression expression) =>
      switch (expression) {
        NovaExpression.happy => const NovaFacePose(),
        NovaExpression.thinking => const NovaFacePose(
          gazeX: .4,
          gazeY: -.5,
          brow: .35,
          smile: -.35,
        ),
        NovaExpression.sleepy => const NovaFacePose(
          openness: .35,
          gazeY: .2,
          brow: -.15,
          smile: .35,
          mouthOpen: .55,
          roundMouth: 1,
        ),
        NovaExpression.surprised => const NovaFacePose(
          openness: 1.12,
          brow: -.5,
          smile: 0,
          mouthOpen: .85,
          roundMouth: 1,
        ),
        NovaExpression.excited => const NovaFacePose(
          openness: 1.08,
          brow: -.25,
          smile: 1,
          mouthOpen: 1,
        ),
        NovaExpression.focused => const NovaFacePose(
          openness: .73,
          gazeY: .28,
          brow: .65,
          smile: .15,
        ),
      };
  NovaFacePose lerp(NovaFacePose b, double t) => NovaFacePose(
    openness: _mix(openness, b.openness, t),
    gazeX: _mix(gazeX, b.gazeX, t),
    gazeY: _mix(gazeY, b.gazeY, t),
    brow: _mix(brow, b.brow, t),
    smile: _mix(smile, b.smile, t),
    mouthOpen: _mix(mouthOpen, b.mouthOpen, t),
    roundMouth: _mix(roundMouth, b.roundMouth, t),
  );
}
