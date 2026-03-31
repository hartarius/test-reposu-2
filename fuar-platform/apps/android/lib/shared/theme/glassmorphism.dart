import 'dart:ui';
import 'package:flutter/material.dart';

/// Glassmorphism design system constants and utilities
class GlassTheme {
  GlassTheme._();

  // ═══════════════════════════════════════════════════════════════════
  // GRADIENT COLORS - Corporate modern palette
  // ═══════════════════════════════════════════════════════════════════

  /// Primary gradient - Deep Corporate Blue to Steel Blue
  static const List<Color> primaryGradient = [
    Color(0xFF0F172A), // Very deep slate/blue
    Color(0xFF334155), // Lighter slate
  ];

  /// Secondary gradient - Elegant Gray
  static const List<Color> secondaryGradient = [
    Color(0xFF475569), // Slate 600
    Color(0xFF64748B), // Slate 500
  ];

  /// Accent gradient - Corporate Teal/Cyan
  static const List<Color> accentGradient = [
    Color(0xFF0F766E), // Teal 700
    Color(0xFF0EA5E9), // Cyan 500
  ];

  /// Dark background gradient - Premium dark corporate background
  static const List<Color> darkBackgroundGradient = [
    Color(0xFF050B14), // Very dark navy/slate
    Color(0xFF111827), // Deep slate
    Color(0xFF0F172A), // Slate 900
  ];

  /// Light background gradient - Premium light corporate
  static const List<Color> lightBackgroundGradient = [
    Color(0xFFF8FAFC), // Slate 50
    Color(0xFFF1F5F9), // Slate 100
    Color(0xFFE2E8F0), // Slate 200
  ];

  // ═══════════════════════════════════════════════════════════════════
  // GLASS PROPERTIES
  // ═══════════════════════════════════════════════════════════════════

  /// Standard blur amount for glass effect
  static const double standardBlur = 24.0;

  /// Light blur for subtle glass
  static const double lightBlur = 12.0;

  /// Heavy blur for prominent glass
  static const double heavyBlur = 36.0;

  /// Glass opacity for dark theme (slightly lower for cleaner look)
  static const double darkGlassOpacity = 0.12;

  /// Glass opacity for light theme
  static const double lightGlassOpacity = 0.20;

  /// Border opacity for glass containers
  static const double borderOpacity = 0.15;

  /// Border width for glass containers
  static const double borderWidth = 1.0;

  /// Standard border radius
  static const double borderRadius = 16.0;

  /// Card border radius
  static const double cardBorderRadius = 20.0;

  /// Button border radius
  static const double buttonBorderRadius = 12.0;

  // ═══════════════════════════════════════════════════════════════════
  // COLORS
  // ═══════════════════════════════════════════════════════════════════

  /// Primary color (Corporate Indigo)
  static const Color primary = Color(0xFF3730A3);

  /// Secondary color (Corporate Slate)
  static const Color secondary = Color(0xFF475569);

  /// Accent color (Corporate Sky Blue)
  static const Color accent = Color(0xFF0EA5E9);

  /// Success color
  static const Color success = Color(0xFF10B981);

  /// Warning color
  static const Color warning = Color(0xFFF59E0B);

  /// Error color
  static const Color error = Color(0xFFEF4444);

  /// Dark surface color (for glass)
  static const Color darkSurface = Color(0xFF1E1E2E);

  /// Light surface color (for glass)
  static const Color lightSurface = Color(0xFFFFFFFF);

  // ═══════════════════════════════════════════════════════════════════
  // SHADOWS
  // ═══════════════════════════════════════════════════════════════════

  /// Subtle shadow for glass cards
  static List<BoxShadow> get subtleShadow => [
        BoxShadow(
          color: Colors.black.withOpacity(0.1),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ];

  /// Prominent shadow for elevated elements
  static List<BoxShadow> get prominentShadow => [
        BoxShadow(
          color: Colors.black.withOpacity(0.2),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
        BoxShadow(
          color: primary.withOpacity(0.1),
          blurRadius: 40,
          offset: const Offset(0, 16),
        ),
      ];

  /// Glow effect for accent elements
  static List<BoxShadow> glowShadow(Color color) => [
        BoxShadow(
          color: color.withOpacity(0.4),
          blurRadius: 20,
          spreadRadius: 2,
        ),
      ];
}

/// A container with glassmorphism effect
class GlassContainer extends StatelessWidget {
  final Widget child;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final double blur;
  final double opacity;
  final Color? borderColor;
  final Border? border;
  final Color? backgroundColor;
  final List<BoxShadow>? shadows;
  final Gradient? gradient;
  final VoidCallback? onTap;

  const GlassContainer({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.padding,
    this.margin,
    this.borderRadius = GlassTheme.borderRadius,
    this.blur = GlassTheme.standardBlur,
    this.opacity = GlassTheme.darkGlassOpacity,
    this.borderColor,
    this.border,
    this.backgroundColor,
    this.shadows,
    this.gradient,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveOpacity = isDark ? opacity : opacity * 1.5;
    final effectiveBorderColor = borderColor ??
        (isDark
            ? Colors.white.withOpacity(GlassTheme.borderOpacity)
            : Colors.white.withOpacity(0.5));

    Widget container = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          width: width,
          height: height,
          padding: padding,
          decoration: BoxDecoration(
            color: backgroundColor,
            gradient: backgroundColor == null
                ? (gradient ??
                    LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? [
                              Colors.white.withOpacity(effectiveOpacity),
                              Colors.white.withOpacity(effectiveOpacity * 0.5),
                            ]
                          : [
                              Colors.white.withOpacity(0.7),
                              Colors.white.withOpacity(0.5),
                            ],
                    ))
                : null,
            borderRadius: BorderRadius.circular(borderRadius),
            border: border ??
                Border.all(
                  color: effectiveBorderColor,
                  width: GlassTheme.borderWidth,
                ),
            boxShadow: shadows ?? GlassTheme.subtleShadow,
          ),
          child: child,
        ),
      ),
    );

    if (margin != null) {
      container = Padding(padding: margin!, child: container);
    }

    if (onTap != null) {
      container = InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: container,
      );
    }

    return container;
  }
}

/// A card with glassmorphism effect - optimized for fair cards
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final double borderRadius;
  final bool elevated;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.onTap,
    this.borderRadius = GlassTheme.cardBorderRadius,
    this.elevated = false,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      padding: padding,
      margin: margin,
      borderRadius: borderRadius,
      blur: elevated ? GlassTheme.heavyBlur : GlassTheme.standardBlur,
      shadows: elevated ? GlassTheme.prominentShadow : GlassTheme.subtleShadow,
      onTap: onTap,
      child: child,
    );
  }
}

/// A button with glassmorphism effect
class GlassButton extends StatelessWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final bool isPrimary;
  final bool isOutlined;
  final double? width;

  const GlassButton({
    super.key,
    required this.child,
    this.onPressed,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
    this.borderRadius = GlassTheme.buttonBorderRadius,
    this.isPrimary = true,
    this.isOutlined = false,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    if (isPrimary && !isOutlined) {
      return Container(
        width: width,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: GlassTheme.primaryGradient,
          ),
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: GlassTheme.glowShadow(GlassTheme.primary),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(borderRadius),
            child: Padding(
              padding: padding,
              child: DefaultTextStyle(
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
                child: child,
              ),
            ),
          ),
        ),
      );
    }

    return GlassContainer(
      width: width,
      borderRadius: borderRadius,
      blur: GlassTheme.lightBlur,
      onTap: onPressed,
      padding: padding,
      child: child,
    );
  }
}

/// A chip with glassmorphism effect
class GlassChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool selected;
  final Color? selectedColor;
  final Color? backgroundColor;
  final Color? textColor;

  const GlassChip({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.selected = false,
    this.selectedColor,
    this.backgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = selectedColor ?? GlassTheme.primary;
    final effectiveTextColor = textColor ?? (selected ? color : null);

    return GlassContainer(
      borderRadius: 20,
      blur: GlassTheme.lightBlur,
      opacity: selected ? 0.3 : GlassTheme.darkGlassOpacity,
      borderColor: selected ? color.withOpacity(0.5) : null,
      backgroundColor: backgroundColor,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: effectiveTextColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
              color: effectiveTextColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// Animated gradient background for screens
class GradientBackground extends StatelessWidget {
  final Widget child;
  final List<Color>? colors;
  final bool animate;

  const GradientBackground({
    super.key,
    required this.child,
    this.colors,
    this.animate = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gradientColors = colors ??
        (isDark
            ? GlassTheme.darkBackgroundGradient
            : GlassTheme.lightBackgroundGradient);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
      ),
      child: child,
    );
  }
}

/// Floating orb decoration for glassmorphism backgrounds
class FloatingOrb extends StatelessWidget {
  final Color color;
  final double size;
  final double blur;
  final Offset position;

  const FloatingOrb({
    super.key,
    required this.color,
    this.size = 200,
    this.blur = 100,
    this.position = Offset.zero,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: position.dx,
      top: position.dy,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withOpacity(0.6),
              color.withOpacity(0),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: blur,
              spreadRadius: blur / 2,
            ),
          ],
        ),
      ),
    );
  }
}

/// Screen wrapper with glassmorphism background and floating orbs
class GlassScaffold extends StatelessWidget {
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final bool showOrbs;

  const GlassScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.showOrbs = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: appBar,
      backgroundColor:
          isDark ? const Color(0xFF0B1120) : const Color(0xFFF8FAFC),
      body: Stack(
        children: [
          // Elegant solid gradient background without moving shapes directly in scaffold
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? [
                        const Color(0xFF0F172A),
                        const Color(0xFF050B14),
                      ]
                    : [
                        const Color(0xFFF8FAFC),
                        const Color(0xFFE2E8F0),
                      ],
              ),
            ),
          ),
          if (showOrbs) ...[
            FloatingOrb(
              color: GlassTheme.primary,
              size: 400,
              blur: 150,
              position: const Offset(-150, -100),
            ),
            FloatingOrb(
              color: GlassTheme.accent,
              size: 300,
              blur: 150,
              position: Offset(size.width - 150, size.height * 0.4),
            ),
          ],
          SafeArea(child: body),
        ],
      ),
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
    );
  }
}

/// Glass app bar
class GlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final Widget? titleWidget;
  final List<Widget>? actions;
  final Widget? leading;
  final bool centerTitle;
  final double height;

  const GlassAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.actions,
    this.leading,
    this.centerTitle = true,
    this.height = kToolbarHeight,
  });

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
            sigmaX: GlassTheme.standardBlur, sigmaY: GlassTheme.standardBlur),
        child: Container(
          height: preferredSize.height + MediaQuery.of(context).padding.top,
          padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withOpacity(0.1),
                Colors.white.withOpacity(0.05),
              ],
            ),
            border: Border(
              bottom: BorderSide(
                color: Colors.white.withOpacity(0.1),
                width: 1,
              ),
            ),
          ),
          child: NavigationToolbar(
            leading: leading ??
                (Navigator.of(context).canPop()
                    ? IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new),
                        onPressed: () => Navigator.of(context).pop(),
                      )
                    : null),
            middle: titleWidget ??
                (title != null
                    ? Text(
                        title!,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      )
                    : null),
            trailing: actions != null
                ? Row(mainAxisSize: MainAxisSize.min, children: actions!)
                : null,
            centerMiddle: centerTitle,
          ),
        ),
      ),
    );
  }
}
