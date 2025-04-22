import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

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

class AppTheme {
  final int selectedColor;

  AppTheme({
    this.selectedColor = 0,
  })  : assert(selectedColor >= 0, 'Selected color must be greater than or equal to 0'),
        assert(selectedColor < colorList.length, 'Selected color must be less than ${colorList.length}');

  CupertinoThemeData getTheme() => CupertinoThemeData(
        primaryColor: colorList[selectedColor],
        scaffoldBackgroundColor: CupertinoColors.systemGroupedBackground,
        barBackgroundColor: CupertinoColors.systemGrey6,
        textTheme: const CupertinoTextThemeData(
          navTitleTextStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: CupertinoColors.label,
          ),
        ),
      );
}
