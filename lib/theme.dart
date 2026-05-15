import 'package:flutter/material.dart';

const kPrimaryColor = Color(0xFF6A11CB); // Deep Purple
const kAccentColor = Color(0xFF2575FC);  // Blue

final appTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: kPrimaryColor,
    primary: kPrimaryColor,
    secondary: kAccentColor,
  ),
  scaffoldBackgroundColor: Colors.white,
  fontFamily: 'Poppins',
  useMaterial3: true,
);
