import 'package:flutter/material.dart';

/// Widget to ensure button text always fits in a single line
/// Uses FittedBox to scale down text if needed on smaller screens
class SingleLineButtonText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final double minFontSize;
  final double maxFontSize;

  const SingleLineButtonText(
    this.text, {
    super.key,
    this.style,
    this.minFontSize = 10.0,
    this.maxFontSize = 16.0,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate appropriate font size based on available width
        final textPainter = TextPainter(
          text: TextSpan(
            text: text,
            style: style ?? Theme.of(context).textTheme.labelLarge,
          ),
          maxLines: 1,
          textDirection: TextDirection.ltr,
        )..layout();

        final textWidth = textPainter.width;
        final availableWidth = constraints.maxWidth;

        // If text fits, show it normally
        if (textWidth <= availableWidth) {
          return Text(
            text,
            style: style,
            maxLines: 1,
            overflow: TextOverflow.visible,
          );
        }

        // If text doesn't fit, use FittedBox to scale it down
        return FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            style: style,
            maxLines: 1,
            overflow: TextOverflow.visible,
          ),
        );
      },
    );
  }
}
