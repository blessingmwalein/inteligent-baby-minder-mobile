import 'package:flutter/animation.dart';

class AppMotion {
  AppMotion._();
  static const Duration fast = Duration(milliseconds: 120);
  static const Duration base = Duration(milliseconds: 220);
  static const Duration slow = Duration(milliseconds: 400);

  static const Curve emphasized = Curves.easeOutCubic;
  static const Curve standard   = Curves.easeInOutCubic;
  static const Curve decelerate = Curves.decelerate;
}
