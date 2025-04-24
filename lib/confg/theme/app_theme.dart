import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Lista de colores disponibles
const colorList = <Color>[
  Colors.blue,
  Colors.blueAccent,
  Colors.lightBlue,
  Colors.lightBlueAccent,
  Colors.green,
  Colors.red,
  Colors.purple,
  Colors.deepPurple,
  Colors.orange,
  Colors.pink,
  Colors.pinkAccent
];

/// Mapa de colores a nombres legibles
Map colorNamesMap = {
  Colors.blue: 'Azul',
  Colors.blueAccent: 'Azul Intenso',
  Colors.lightBlue: 'Celeste',
  Colors.lightBlueAccent: 'Celeste Claro',
  Colors.green: 'Verde',
  Colors.red: 'Rojo',
  Colors.purple: 'Púrpura',
  Colors.deepPurple: 'Púrpura Oscuro',
  Colors.orange: 'Naranja',
  Colors.pink: 'Rosa',
  Colors.pinkAccent: 'Rosa Intenso',
};

class AppTheme {
  final int selectedColor;
  final bool isDarkMode;

  AppTheme({
    this.selectedColor = 0,
    this.isDarkMode = false,
  })  : assert(selectedColor >= 0, 'Selected color must be greater than 0'),
        assert(selectedColor < colorList.length,
            'Selected color must be less or equal than ${colorList.length - 1}');

  ThemeData getTheme() => ThemeData(
        useMaterial3: true,
        brightness: isDarkMode ? Brightness.dark : Brightness.light,
        colorSchemeSeed: colorList[selectedColor],
        appBarTheme: const AppBarTheme(centerTitle: false),
      );

  AppTheme copyWith({
    int? selectedColor,
    bool? isDarkMode,
  }) =>
      AppTheme(
        selectedColor: selectedColor ?? this.selectedColor,
        isDarkMode: isDarkMode ?? this.isDarkMode,
      );
}
