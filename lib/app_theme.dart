import 'package:flutter/material.dart';

class AppTheme {
  static const Color purple = Color(0xFF534AB7);
  static const Color purpleLight = Color(0xFFEEEDFE);
  static const Color purpleDark = Color(0xFF3C3489);

  static const Color teal = Color(0xFF1D9E75);
  static const Color tealLight = Color(0xFFE1F5EE);
  static const Color tealDark = Color(0xFF085041);

  static const Color coral = Color(0xFFD85A30);
  static const Color coralLight = Color(0xFFFAECE7);
  static const Color coralDark = Color(0xFF712B13);

  static const Color amber = Color(0xFFBA7517);
  static const Color amberLight = Color(0xFFFAEEDA);
  static const Color amberDark = Color(0xFF633806);

  static const Color blue = Color(0xFF185FA5);
  static const Color blueLight = Color(0xFFE6F1FB);
  static const Color blueDark = Color(0xFF0C447C);

  static const Color redColor = Color(0xFFE24B4A);
  static const Color redLight = Color(0xFFFCEBEB);
  static const Color redDark = Color(0xFF791F1F);

  static const Color grey = Color(0xFF5F5E5A);
  static const Color greyLight = Color(0xFFF1EFE8);

  static Color avatarBackground(String colorName) {
    switch (colorName) {
      case 'coral':
        return coralLight;
      case 'teal':
        return tealLight;
      case 'amber':
        return amberLight;
      case 'purple':
        return purpleLight;
      case 'blue':
        return blueLight;
      default:
        return greyLight;
    }
  }

  static Color avatarForeground(String colorName) {
    switch (colorName) {
      case 'coral':
        return coralDark;
      case 'teal':
        return tealDark;
      case 'amber':
        return amberDark;
      case 'purple':
        return purpleDark;
      case 'blue':
        return blueDark;
      default:
        return grey;
    }
  }

  static const Color plannedBlue = Color(0xFF42A5F5);
  static const Color plannedBlueLight = Color(0xFFE3F2FD);

  static Color counterColor(String status) {
    switch (status) {
      case 'red':
        return redColor;
      case 'soon':
        return purple;
      case 'planned':
        return plannedBlue;
      default:
        return teal;
    }
  }

  static ThemeData get theme => ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: purple),
    useMaterial3: true,
    fontFamily: 'Roboto',
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: Color(0xFF2C2C2A),
      elevation: 0,
      scrolledUnderElevation: 0.5,
      titleTextStyle: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w500,
        color: Color(0xFF2C2C2A),
      ),
    ),
    scaffoldBackgroundColor: const Color(0xFFF1EFE8),
    cardTheme: const CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.only(bottom: 8),
    ),
  );
  static const Map<String, String> friendCategories = {
    'Familie': 'red',
    'Enge Freunde': 'purple',
    'Freundeskreis': 'blue',
    'Kinder/Familien': 'amber',
    'Arbeit/Verein': 'teal',
    'Sonstige': 'grey',
  };

  static Color categoryColor(String category) {
    switch (category) {
      case 'Familie':
        return redColor;
      case 'Enge Freunde':
        return purple;
      case 'Freundeskreis':
        return blue;
      case 'Kinder/Familien':
        return amber;
      case 'Arbeit/Verein':
        return teal;
      default:
        return grey;
    }
  }

  static Color categoryColorLight(String category) {
    switch (category) {
      case 'Familie':
        return redLight;
      case 'Enge Freunde':
        return purpleLight;
      case 'Freundeskreis':
        return blueLight;
      case 'Kinder/Familien':
        return amberLight;
      case 'Arbeit/Verein':
        return tealLight;
      default:
        return greyLight;
    }
  }
}
