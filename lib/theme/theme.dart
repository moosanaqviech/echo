import 'package:flutter/material.dart';
import 'colors.dart';

class EchoTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: EchoColors.paper,
    colorScheme: const ColorScheme.light(
      surface: EchoColors.paper,
      primary: EchoColors.ochre,
      onPrimary: EchoColors.paper,
      onSurface: EchoColors.ink,
    ),
    splashColor: EchoColors.paperDeep,
    highlightColor: EchoColors.paperDeep,
  );
}