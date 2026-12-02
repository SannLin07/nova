import 'package:flutter/animation.dart';

abstract final class MotionTokens {
  static const ambient = Duration(seconds: 48);
  static const character = Duration(milliseconds: 5200);
  static const transition = Duration(milliseconds: 450);
  static const reveal = Duration(milliseconds: 3200);
  static const world = Duration(milliseconds: 900);
  static const curve = Curves.easeInOutCubic;
}
