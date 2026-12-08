import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Poppins text style used by the green HireNear screens.
TextStyle hnStyle(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = Colors.black87,
  double? height,
  TextDecoration? decoration,
}) {
  return GoogleFonts.poppins(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    decoration: decoration,
    decorationColor: color,
  );
}
