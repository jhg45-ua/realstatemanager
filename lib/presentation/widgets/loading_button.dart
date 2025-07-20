import 'package:flutter/material.dart';

// Custom button widget that displays a loading indicator when processing
// Automatically disables the button and shows a spinner during loading states
class LoadingButton extends StatelessWidget {
  final VoidCallback? onPressed;    // Callback function when button is pressed
  final bool isLoading;             // Whether to show loading state
  final String text;                // Button text to display
  final Widget? iconWidget;         // Custom widget icon (takes precedence over icon)
  final IconData? icon;             // Icon data for standard icon
  final ButtonStyle? style;         // Custom button styling
  final double indicatorSize;       // Size of the loading indicator

  // Constructor for the LoadingButton widget
  const LoadingButton({
    super.key,
    required this.onPressed,
    required this.isLoading,
    required this.text,
    this.iconWidget,
    this.icon,
    this.style,
    this.indicatorSize = 24.0,
  });

  // Builds the LoadingButton widget
  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      // Disable button when loading to prevent multiple submissions
      onPressed: isLoading ? null : onPressed,
      style: style,
      child: SizedBox(
        height: indicatorSize,
        child: Center(
          child: isLoading
              ? SizedBox(
                  width: indicatorSize,
                  height: indicatorSize,
                  child: CircularProgressIndicator(strokeWidth: 1.5),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Show custom widget icon if provided
                    if (iconWidget != null) ...[
                      iconWidget!,
                      const SizedBox(width: 8),
                    ] 
                    // Show standard icon if provided and no custom widget
                    else if (icon != null) ...[
                      Icon(icon, size: 20),
                      const SizedBox(width: 8),
                    ],
                    Text(text),
                  ],
                ),
        ),
      ),
    );
  }
}
