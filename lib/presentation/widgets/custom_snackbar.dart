import 'package:flutter/material.dart';

// Custom snackbar for the app
// Shows a snackbar with a message and an action button
void showCustomSnackbar(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).clearSnackBars();

    final snackbar = SnackBar(
      content: Text(msg),
      action: SnackBarAction(label: 'Ok!', onPressed: (){}),
      duration: const Duration(seconds: 4),
    );

    ScaffoldMessenger.of(context).showSnackBar(snackbar);
}