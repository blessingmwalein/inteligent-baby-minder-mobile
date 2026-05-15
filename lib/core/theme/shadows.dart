import 'package:flutter/material.dart';

class AppShadows {
  AppShadows._();

  static List<BoxShadow> e1(Brightness brightness) => brightness == Brightness.light
      ? const [
          BoxShadow(color: Color(0x14C35C2F), blurRadius: 8, offset: Offset(0, 2)),
        ]
      : const [
          BoxShadow(color: Color(0x66000000), blurRadius: 8, offset: Offset(0, 2)),
        ];

  static List<BoxShadow> e2(Brightness brightness) => brightness == Brightness.light
      ? const [
          BoxShadow(color: Color(0x1FC35C2F), blurRadius: 16, offset: Offset(0, 6)),
        ]
      : const [
          BoxShadow(color: Color(0x80000000), blurRadius: 16, offset: Offset(0, 6)),
        ];

  static List<BoxShadow> e3(Brightness brightness) => brightness == Brightness.light
      ? const [
          BoxShadow(color: Color(0x29C35C2F), blurRadius: 24, offset: Offset(0, 10)),
        ]
      : const [
          BoxShadow(color: Color(0xA8000000), blurRadius: 24, offset: Offset(0, 10)),
        ];
}
