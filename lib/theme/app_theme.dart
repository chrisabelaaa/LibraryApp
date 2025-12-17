// app_theme.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

final ThemeData myCustomTheme = ThemeData(
  // Reverted to blue primary swatch
  primarySwatch: Colors.blue,
  // Added visual density for adaptive layout
  visualDensity: VisualDensity.adaptivePlatformDensity,
  // Use Lora from Google Fonts for the whole app
  textTheme: GoogleFonts.loraTextTheme(),
  // ... other theme properties
);
