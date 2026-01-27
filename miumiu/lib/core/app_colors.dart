import 'package:flutter/material.dart';

class AppColors {
  static const primaryGradient = LinearGradient(
    colors: [Color(0xFF6295FB), Color(0xFFC778D1), Color(0xFFF07952)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Gradien Latar Belakang Auth 
  static const bgAuthGradient = LinearGradient(
    colors: [Color(0xFFFFB2D1), Color(0xFFFDE1D3)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  static const purpleBtn = Color(0xFFC792DF);
}