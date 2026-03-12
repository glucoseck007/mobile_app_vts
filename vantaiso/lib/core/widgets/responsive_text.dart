import 'package:flutter/material.dart';

/// A responsive text widget that automatically adjusts font size based on available space
/// and prevents text overflow issues across different screen sizes.
class ResponsiveText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;
  final bool softWrap;
  final double? minFontSize;
  final double? maxFontSize;
  final bool scaleFactor;

  const ResponsiveText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow,
    this.textAlign,
    this.softWrap = true,
    this.minFontSize,
    this.maxFontSize,
    this.scaleFactor = true,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final baseStyle = style ?? Theme.of(context).textTheme.bodyMedium;
        final baseFontSize = baseStyle?.fontSize ?? 14.0;

        // Calculate responsive font size based on screen width
        final screenWidth = MediaQuery.of(context).size.width;
        double responsiveFontSize = baseFontSize;

        if (scaleFactor) {
          if (screenWidth < 320) {
            responsiveFontSize = baseFontSize * 0.85;
          } else if (screenWidth < 360) {
            responsiveFontSize = baseFontSize * 0.9;
          } else if (screenWidth < 400) {
            responsiveFontSize = baseFontSize * 0.95;
          }
        }

        // Apply min/max constraints
        if (minFontSize != null && responsiveFontSize < minFontSize!) {
          responsiveFontSize = minFontSize!;
        }
        if (maxFontSize != null && responsiveFontSize > maxFontSize!) {
          responsiveFontSize = maxFontSize!;
        }

        final adjustedStyle = baseStyle?.copyWith(fontSize: responsiveFontSize);

        return FittedBox(
          fit: BoxFit.scaleDown,
          alignment: textAlign == TextAlign.center
              ? Alignment.center
              : (textAlign == TextAlign.end
                    ? Alignment.centerRight
                    : Alignment.centerLeft),
          child: Text(
            text,
            style: adjustedStyle,
            maxLines: maxLines,
            overflow: overflow ?? TextOverflow.visible,
            textAlign: textAlign,
            softWrap: softWrap,
          ),
        );
      },
    );
  }
}

/// A responsive text widget that ensures text fits within a Row
/// Perfect for labels with values or multi-part text in rows
class ResponsiveRowText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final int flex;
  final TextAlign? textAlign;

  const ResponsiveRowText(
    this.text, {
    super.key,
    this.style,
    this.flex = 1,
    this.textAlign,
  });

  @override
  Widget build(BuildContext context) {
    return Flexible(
      flex: flex,
      child: ResponsiveText(
        text,
        style: style,
        textAlign: textAlign,
        maxLines: 1,
      ),
    );
  }
}
