import 'package:flutter/material.dart';

// Responsive breakpoints for the app
class Responsive {
  static const double smallMobileBreakpoint = 360;
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 900;
  static const double desktopBreakpoint = 1200;

  static bool isSmallMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < smallMobileBreakpoint;

  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < mobileBreakpoint;

  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= mobileBreakpoint &&
      MediaQuery.of(context).size.width < tabletBreakpoint;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= tabletBreakpoint;

  static int getGridCrossAxisCount(BuildContext context) {
    if (isDesktop(context)) return 4;
    if (isTablet(context)) return 3;
    if (isSmallMobile(context)) {
      return 2; // Ensure small screens don't get too cramped
    }
    return 2;
  }

  static double getHorizontalPadding(BuildContext context) {
    if (isDesktop(context)) return 32;
    if (isTablet(context)) return 24;
    if (isSmallMobile(context)) return 12;
    return 16;
  }

  static double getVerticalSpacing(BuildContext context) {
    if (isDesktop(context)) return 32;
    if (isTablet(context)) return 24;
    if (isSmallMobile(context)) return 12;
    return 16;
  }

  // New method to get adaptive font size
  static double getAdaptiveFontSize(BuildContext context, double baseSize) {
    if (isSmallMobile(context)) return baseSize * 0.9;
    return baseSize;
  }

  // New method to check if screen height is constrained
  static bool isConstrainedHeight(BuildContext context) {
    return MediaQuery.of(context).size.height < 700;
  }

  // Get adaptive button size
  static Size getButtonSize(BuildContext context) {
    if (isSmallMobile(context)) return const Size(double.infinity, 44);
    if (isMobile(context)) return const Size(double.infinity, 48);
    return const Size(double.infinity, 52);
  }

  // Get adaptive icon size
  static double getIconSize(BuildContext context, {double baseSize = 24}) {
    if (isSmallMobile(context)) return baseSize * 0.9;
    if (isDesktop(context)) return baseSize * 1.2;
    return baseSize;
  }

  // Get adaptive app bar height
  static double getAppBarHeight(BuildContext context) {
    if (isSmallMobile(context)) return 52;
    return kToolbarHeight;
  }

  // Get adaptive card margin
  static EdgeInsets getCardMargin(BuildContext context) {
    if (isSmallMobile(context)) return const EdgeInsets.all(8);
    if (isMobile(context)) return const EdgeInsets.all(12);
    return const EdgeInsets.all(16);
  }

  // Get adaptive card padding
  static EdgeInsets getCardPadding(BuildContext context) {
    if (isSmallMobile(context)) return const EdgeInsets.all(12);
    if (isMobile(context)) return const EdgeInsets.all(16);
    return const EdgeInsets.all(20);
  }

  // Check if should use compact layout
  static bool shouldUseCompactLayout(BuildContext context) {
    return isSmallMobile(context) || isConstrainedHeight(context);
  }
}

// Theme utilities
class ThemeUtils {
  static bool isDarkMode(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }

  static Color getCardColor(BuildContext context) {
    return Theme.of(context).cardColor;
  }

  static Color getSurfaceColor(BuildContext context) {
    return Theme.of(context).colorScheme.surface;
  }

  static Color getBackgroundColor(BuildContext context) {
    return Theme.of(context).colorScheme.surface;
  }

  static Color getPrimaryColor(BuildContext context) {
    return Theme.of(context).colorScheme.primary;
  }

  static Color getOnSurfaceColor(BuildContext context) {
    return Theme.of(context).colorScheme.onSurface;
  }

  static Color getOnSurfaceVariantColor(BuildContext context) {
    return Theme.of(context).colorScheme.onSurfaceVariant;
  }

  static Color getErrorColor(BuildContext context) {
    return Theme.of(context).colorScheme.error;
  }

  static Color getSuccessColor(BuildContext context) {
    return isDarkMode(context) ? Colors.green[400]! : Colors.green[600]!;
  }

  static Color getWarningColor(BuildContext context) {
    return isDarkMode(context) ? Colors.orange[400]! : Colors.orange[600]!;
  }

  // Get adaptive shadow for cards
  static List<BoxShadow> getCardShadow(BuildContext context) {
    if (isDarkMode(context)) {
      return [
        BoxShadow(
          color: Colors.black.withOpacity(0.3),
          blurRadius: 8,
          offset: const Offset(0, 4),
        ),
      ];
    } else {
      return [
        BoxShadow(
          color: Colors.black.withOpacity(0.1),
          blurRadius: 8,
          offset: const Offset(0, 4),
        ),
      ];
    }
  }

  // Get adaptive border color
  static Color getBorderColor(BuildContext context) {
    return isDarkMode(context)
        ? Colors.white.withOpacity(0.12)
        : Colors.black.withOpacity(0.12);
  }
}

// Custom animated card widget with responsive and theme support
class AnimatedCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets? margin;
  final EdgeInsets? padding;
  final bool useAdaptivePadding;
  final bool useAdaptiveMargin;
  final Color? backgroundColor;
  final double? elevation;
  final BorderRadius? borderRadius;

  const AnimatedCard({
    super.key,
    required this.child,
    this.onTap,
    this.margin,
    this.padding,
    this.useAdaptivePadding = true,
    this.useAdaptiveMargin = true,
    this.backgroundColor,
    this.elevation,
    this.borderRadius,
  });

  @override
  State<AnimatedCard> createState() => _AnimatedCardState();
}

class _AnimatedCardState extends State<AnimatedCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final adaptiveMargin = widget.useAdaptiveMargin
        ? Responsive.getCardMargin(context)
        : widget.margin ?? EdgeInsets.zero;

    final adaptivePadding = widget.useAdaptivePadding
        ? Responsive.getCardPadding(context)
        : widget.padding ?? const EdgeInsets.all(16);

    return GestureDetector(
      onTapDown: widget.onTap != null ? (_) => _controller.forward() : null,
      onTapUp: widget.onTap != null ? (_) => _controller.reverse() : null,
      onTapCancel: widget.onTap != null ? () => _controller.reverse() : null,
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Card(
              margin: adaptiveMargin,
              elevation:
                  widget.elevation ?? (ThemeUtils.isDarkMode(context) ? 8 : 4),
              color: widget.backgroundColor ?? ThemeUtils.getCardColor(context),
              shape: RoundedRectangleBorder(
                borderRadius: widget.borderRadius ?? BorderRadius.circular(12),
                side: BorderSide(
                  color: ThemeUtils.getBorderColor(context),
                  width: 0.5,
                ),
              ),
              child: Padding(padding: adaptivePadding, child: widget.child),
            ),
          );
        },
      ),
    );
  }
}

// Responsive app bar widget
class ResponsiveAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool automaticallyImplyLeading;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? elevation;
  final bool centerTitle;

  const ResponsiveAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
    this.automaticallyImplyLeading = true,
    this.backgroundColor,
    this.foregroundColor,
    this.elevation,
    this.centerTitle = true,
  });

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.bold,
      fontSize: Responsive.getAdaptiveFontSize(context, 20),
      color: foregroundColor ?? ThemeUtils.getOnSurfaceColor(context),
    );

    return AppBar(
      title: Text(title, style: titleStyle),
      centerTitle: centerTitle,
      elevation: elevation ?? 0,
      backgroundColor: backgroundColor ?? ThemeUtils.getSurfaceColor(context),
      foregroundColor: foregroundColor ?? ThemeUtils.getOnSurfaceColor(context),
      leading: leading,
      automaticallyImplyLeading: automaticallyImplyLeading,
      actions: actions,
      toolbarHeight: Responsive.getAppBarHeight(context),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

// Responsive button widget
class ResponsiveButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isSecondary;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const ResponsiveButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.isSecondary = false,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final buttonSize = Responsive.getButtonSize(context);
    final iconSize = Responsive.getIconSize(context, baseSize: 20);

    Widget child = isLoading
        ? SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color:
                  foregroundColor ??
                  (isSecondary
                      ? ThemeUtils.getPrimaryColor(context)
                      : Colors.white),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: iconSize),
                const SizedBox(width: 8),
              ],
              Text(
                text,
                style: TextStyle(
                  fontSize: Responsive.getAdaptiveFontSize(context, 16),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          );

    if (isSecondary) {
      return SizedBox(
        width: buttonSize.width,
        height: buttonSize.height,
        child: OutlinedButton(
          onPressed: isLoading ? null : onPressed,
          style: OutlinedButton.styleFrom(
            backgroundColor: backgroundColor,
            foregroundColor:
                foregroundColor ?? ThemeUtils.getPrimaryColor(context),
            side: BorderSide(color: ThemeUtils.getPrimaryColor(context)),
          ),
          child: child,
        ),
      );
    }

    return SizedBox(
      width: buttonSize.width,
      height: buttonSize.height,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor:
              backgroundColor ?? ThemeUtils.getPrimaryColor(context),
          foregroundColor: foregroundColor ?? Colors.white,
        ),
        child: child,
      ),
    );
  }
}

// Gradient background container
class GradientContainer extends StatelessWidget {
  final Widget child;
  final List<Color>? colors;
  final Alignment begin;
  final Alignment end;

  const GradientContainer({
    super.key,
    required this.child,
    this.colors,
    this.begin = Alignment.topLeft,
    this.end = Alignment.bottomRight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: begin,
          end: end,
          colors:
              colors ??
              [
                Theme.of(context).colorScheme.primary,
                Theme.of(context).colorScheme.primaryContainer,
              ],
        ),
      ),
      child: child,
    );
  }
}

// Shimmer loading effect widget
class ShimmerLoading extends StatefulWidget {
  final Widget child;
  final bool isLoading;

  const ShimmerLoading({
    super.key,
    required this.child,
    this.isLoading = false,
  });

  @override
  State<ShimmerLoading> createState() => _ShimmerLoadingState();
}

class _ShimmerLoadingState extends State<ShimmerLoading>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animation = Tween<double>(
      begin: -2.0,
      end: 2.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.linear));

    if (widget.isLoading) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(ShimmerLoading oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isLoading) {
      _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isLoading) {
      return widget.child;
    }

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return ShaderMask(
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.topRight,
              colors: const [Colors.grey, Colors.white, Colors.grey],
              stops: [
                (_animation.value - 1.0).clamp(0.0, 1.0),
                _animation.value.clamp(0.0, 1.0),
                (_animation.value + 1.0).clamp(0.0, 1.0),
              ],
            ).createShader(bounds);
          },
          child: widget.child,
        );
      },
    );
  }
}

// Custom badge widget for notifications
class NotificationBadge extends StatelessWidget {
  final int count;
  final Widget child;

  const NotificationBadge({
    super.key,
    required this.count,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topRight,
      children: [
        child,
        if (count > 0)
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.error,
              borderRadius: BorderRadius.circular(10),
            ),
            constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
            child: Text(
              count > 99 ? '99+' : count.toString(),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onError,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }
}

// ResponsiveWidget for layout switching
class ResponsiveWidget extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;

  const ResponsiveWidget({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  @override
  Widget build(BuildContext context) {
    if (Responsive.isDesktop(context) && desktop != null) {
      return desktop!;
    }
    if (Responsive.isTablet(context) && tablet != null) {
      return tablet!;
    }
    return mobile;
  }
}
