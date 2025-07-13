import 'package:flutter/material.dart';

/// Available color list for theme customization
const colorList = <Color>[
  Colors.blue,
  Colors.blueAccent,
  Colors.lightBlue,
  Colors.lightBlueAccent
];

/// Map of colors to readable names in Spanish (for UI display)
Map colorNamesMap = {
  Colors.blue: 'Azul',
  Colors.blueAccent: 'Azul Intenso',
  Colors.lightBlue: 'Celeste',
  Colors.lightBlueAccent: 'Celeste Claro'
};

/// Application theme configuration class
/// Handles color scheme selection and dark/light mode toggling
class AppTheme {
  final int selectedColor;
  final bool isDarkMode;

  AppTheme({
    this.selectedColor = 0,
    this.isDarkMode = false,
  })  : assert(selectedColor >= 0, 'Selected color must be greater than 0'),
        assert(selectedColor < colorList.length,
            'Selected color must be less or equal than ${colorList.length - 1}');

  /// Generates the theme data based on current configuration
  ThemeData getTheme() => ThemeData(
        useMaterial3: true,
        brightness: isDarkMode ? Brightness.dark : Brightness.light,
        colorSchemeSeed: colorList[selectedColor],
        appBarTheme: const AppBarTheme(centerTitle: false),
      );

  /// Creates a copy of the current theme with updated properties
  AppTheme copyWith({
    int? selectedColor,
    bool? isDarkMode,
  }) =>
      AppTheme(
        selectedColor: selectedColor ?? this.selectedColor,
        isDarkMode: isDarkMode ?? this.isDarkMode,
      );
}
