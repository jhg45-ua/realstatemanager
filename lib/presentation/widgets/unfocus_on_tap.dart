import 'package:flutter/material.dart';

// Widget that unfocuses any active text field when tapped outside of it
// Place this widget around any screen or widget that contains text fields
class UnfocusOnTap extends StatelessWidget {
  final Widget child;

  const UnfocusOnTap({
    super.key,
    required this.child,
  });

  // Builds the UnfocusOnTap widget
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {
        // Unfocus any active text field when tapped outside of it
        FocusScope.of(context).unfocus();
      },
      child: child,
    );
  }
} 