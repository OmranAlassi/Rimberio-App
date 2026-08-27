import 'package:flutter/material.dart';

class AppMotion {
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration page = Duration(milliseconds: 320);
  static const Duration tab = Duration(milliseconds: 280);
  static const Duration content = Duration(milliseconds: 420);
  static const Duration dialog = Duration(milliseconds: 260);
  static const Curve easeOut = Curves.easeOutCubic;
  static const Curve easeInOut = Curves.easeInOutCubic;
}
