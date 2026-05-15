import 'package:flutter/material.dart';

/// Raw brand palette. Do not consume directly from widgets — use
/// [Theme.of(context).colorScheme] or [AppSemanticColors] instead.
class AppPalette {
  AppPalette._();

  // Terracotta scale (primary)
  static const Color terracotta50  = Color(0xFFFBEEE5);
  static const Color terracotta100 = Color(0xFFFADAC4);
  static const Color terracotta200 = Color(0xFFF1B58F);
  static const Color terracotta300 = Color(0xFFE48560);
  static const Color terracotta400 = Color(0xFFD46D40);
  static const Color terracotta500 = Color(0xFFC35C2F);
  static const Color terracotta600 = Color(0xFFA84A22);
  static const Color terracotta700 = Color(0xFF833718);
  static const Color terracotta800 = Color(0xFF5A2A14);
  static const Color terracotta900 = Color(0xFF3A1B0D);

  // Teal scale (secondary)
  static const Color teal50  = Color(0xFFE6F0F0);
  static const Color teal100 = Color(0xFFC8DDDC);
  static const Color teal200 = Color(0xFF9CC1BF);
  static const Color teal300 = Color(0xFF7FB0AC);
  static const Color teal400 = Color(0xFF538784);
  static const Color teal500 = Color(0xFF2E4F4F);
  static const Color teal600 = Color(0xFF223D3D);
  static const Color teal700 = Color(0xFF182C2C);
  static const Color teal800 = Color(0xFF101F1F);
  static const Color teal900 = Color(0xFF071212);

  // Warm neutral scale
  static const Color neutral0   = Color(0xFFFFFBF7);
  static const Color neutral50  = Color(0xFFF8F2EC);
  static const Color neutral100 = Color(0xFFF2E8DD);
  static const Color neutral200 = Color(0xFFE7DCCB);
  static const Color neutral300 = Color(0xFFCBBFA9);
  static const Color neutral400 = Color(0xFF9C8E78);
  static const Color neutral500 = Color(0xFF6E624F);
  static const Color neutral600 = Color(0xFF4F4738);
  static const Color neutral700 = Color(0xFF332E25);
  static const Color neutral800 = Color(0xFF22201C);
  static const Color neutral900 = Color(0xFF1A1714);

  // Semantic colors (light)
  static const Color success = Color(0xFF4F8A6B);
  static const Color warning = Color(0xFFD89A2B);
  static const Color danger  = Color(0xFFC44545);
  static const Color info    = Color(0xFF3D6B8C);
}
