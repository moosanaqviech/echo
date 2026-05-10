import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colors.dart';

class EchoType {
  // Caveat — reserved for the caveat epigraph. ONE USE ONLY per entry.
  static TextStyle caveat({double size = 18, Color? color}) =>
      GoogleFonts.caveat(fontSize: size, color: color ?? EchoColors.ink, height: 1.3);

  // Crimson Pro — editorial serif
  static TextStyle serifDisplay({double size = 28, FontWeight w = FontWeight.w500, Color? color}) =>
      GoogleFonts.crimsonPro(fontSize: size, fontWeight: w, color: color ?? EchoColors.ink, height: 1.2);

  static TextStyle serifBody({double size = 16, Color? color}) =>
      GoogleFonts.crimsonPro(fontSize: size, fontWeight: FontWeight.w400, color: color ?? EchoColors.ink, height: 1.55);

  static TextStyle serifItalic({double size = 16, Color? color}) =>
      GoogleFonts.crimsonPro(fontSize: size, fontStyle: FontStyle.italic, color: color ?? EchoColors.inkSoft, height: 1.4);

  // Mono — labels, timestamps, "echo" wordmark
  static TextStyle monoLabel({double size = 11, Color? color}) =>
      GoogleFonts.jetBrainsMono(fontSize: size, fontWeight: FontWeight.w500, letterSpacing: 0.8, color: color ?? EchoColors.inkFaint);
}