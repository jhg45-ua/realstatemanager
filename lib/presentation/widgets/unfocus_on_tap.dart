import 'package:flutter/material.dart';

/// A widget that unfocuses any active text field when tapping outside of it.
/// Wrap this widget around any screen or widget that contains text fields.
class UnfocusOnTap extends StatelessWidget {
  final Widget child;

  const UnfocusOnTap({
    Key? key,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {
        // Unfocus any active text field when tapping outside
        FocusScope.of(context).unfocus();
      },
      child: child,
    );
  }
} 