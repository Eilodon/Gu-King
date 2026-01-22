/// Premium UI Framework - Glassmorphism Implementation
///
/// Features:
/// - Glassmorphism design system
/// - Animated UI components
/// - Faction-themed styling
/// - Responsive layouts
/// - Accessibility support

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../kernel/models/ngu_hanh_faction.dart';

/// Glassmorphism configuration
class GlassConfig {
  final double blur;
  final double opacity;
  final double borderOpacity;
  final double borderRadius;
  final Color borderColor;
  final EdgeInsets padding;
  final EdgeInsets margin;

  const GlassConfig({
    this.blur = 10.0,
    this.opacity = 0.1,
    this.borderOpacity = 0.2,
    this.borderRadius = 16.0,
    this.borderColor = Colors.white,
    this.padding = const EdgeInsets.all(16),
    this.margin = const EdgeInsets.all(8),
  });

  /// Light theme glass
  static const GlassConfig light = GlassConfig(
    blur: 12.0,
    opacity: 0.15,
    borderOpacity: 0.3,
    borderRadius: 20.0,
    borderColor: Colors.white,
  );

  /// Dark theme glass
  static const GlassConfig dark = GlassConfig(
    blur: 8.0,
    opacity: 0.05,
    borderOpacity: 0.15,
    borderRadius: 16.0,
    borderColor: Colors.white24,
  );

  /// Faction-specific glass
  static GlassConfig faction(NguHanhFaction faction) {
    final data = NguHanhRegistry.get(faction);
    return GlassConfig(
      blur: 15.0,
      opacity: 0.12,
      borderOpacity: 0.4,
      borderRadius: 20.0,
      borderColor: data.primaryColor,
    );
  }
}

/// Glassmorphism container widget
class GlassContainer extends StatelessWidget {
  final Widget child;
  final GlassConfig config;
  final double? width;
  final double? height;
  final VoidCallback? onTap;
  final bool animate;
  final Duration animationDuration;

  const GlassContainer({
    super.key,
    required this.child,
    this.config = GlassConfig.dark,
    this.width,
    this.height,
    this.onTap,
    this.animate = true,
    this.animationDuration = const Duration(milliseconds: 300),
  });

  @override
  Widget build(BuildContext context) {
    Widget content = _buildGlassContent();

    if (animate) {
      content = _AnimatedGlass(
        duration: animationDuration,
        child: content,
      );
    }

    if (onTap != null) {
      content = GestureDetector(
        onTap: onTap,
        child: content,
      );
    }

    return content;
  }

  Widget _buildGlassContent() {
    return Container(
      width: width,
      height: height,
      margin: config.margin,
      decoration: BoxDecoration(
        // Glass effect
        color: Colors.white.withOpacity(config.opacity),
        borderRadius: BorderRadius.circular(config.borderRadius),
        border: Border.all(
          color: config.borderColor.withOpacity(config.borderOpacity),
          width: 1,
        ),
        // Blur effect
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: config.blur,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(config.borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: config.blur, sigmaY: config.blur),
          child: Container(
            padding: config.padding,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Animated glass container
class _AnimatedGlass extends StatefulWidget {
  final Widget child;
  final Duration duration;

  const _AnimatedGlass({
    required this.child,
    required this.duration,
  });

  @override
  State<_AnimatedGlass> createState() => _AnimatedGlassState();
}

class _AnimatedGlassState extends State<_AnimatedGlass>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.95,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    ));

    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    ));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Opacity(
            opacity: _opacityAnimation.value,
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Premium button with glassmorphism
class GlassButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final NguHanhFaction? faction;
  final GlassConfig? config;
  final IconData? icon;
  final bool isPrimary;
  final bool isLoading;

  const GlassButton({
    super.key,
    required this.text,
    this.onPressed,
    this.faction,
    this.config,
    this.icon,
    this.isPrimary = false,
    this.isLoading = false,
  });

  @override
  State<GlassButton> createState() => _GlassButtonState();
}

class _GlassButtonState extends State<GlassButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _glowAnimation;
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _glowAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    setState(() => _isPressed = true);
    _controller.forward();
    HapticFeedback.lightImpact();
  }

  void _handleTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
    _controller.reverse();
    widget.onPressed?.call();
  }

  void _handleTapCancel() {
    setState(() => _isPressed = false);
    _controller.reverse();
  }

  void _handleHover(bool hovering) {
    setState(() => _isHovered = hovering);
  }

  @override
  Widget build(BuildContext context) {
    final config = widget.config ?? 
        (widget.faction != null ? GlassConfig.faction(widget.faction!) : GlassConfig.dark);
    
    final factionData = widget.faction != null ? NguHanhRegistry.get(widget.faction!) : null;

    return MouseRegion(
      onEnter: (_) => _handleHover(true),
      onExit: (_) => _handleHover(false),
      child: GestureDetector(
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: GlassContainer(
                config: config,
                animate: false,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(config.borderRadius),
                    boxShadow: _isHovered || _isPressed ? [
                      BoxShadow(
                        color: factionData?.primaryColor.withOpacity(0.3) ?? 
                               Colors.white.withOpacity(0.2),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ] : null,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.isLoading)
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              factionData?.primaryColor ?? Colors.white,
                            ),
                          ),
                        )
                      else ...[
                        if (widget.icon != null) ...[
                          Icon(
                            widget.icon,
                            color: factionData?.primaryColor ?? Colors.white,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          widget.text,
                          style: TextStyle(
                            color: factionData?.primaryColor ?? Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Premium stat bar with glassmorphism
class GlassStatBar extends StatelessWidget {
  final String label;
  final String value;
  final double percentage;
  final Color color;
  final IconData? icon;
  final String? suffix;
  final bool animate;

  const GlassStatBar({
    super.key,
    required this.label,
    required this.value,
    required this.percentage,
    required this.color,
    this.icon,
    this.suffix,
    this.animate = true,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      config: GlassConfig.dark,
      animate: animate,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, color: color, size: 16),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    label,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              Text(
                '$value${suffix ?? ''}',
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          // Progress bar
          Container(
            height: 6,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(3),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: AnimatedContainer(
                duration: animate ? const Duration(milliseconds: 300) : Duration.zero,
                width: double.infinity,
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: percentage.clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          color.withOpacity(0.8),
                          color,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(3),
                      boxShadow: [
                        BoxShadow(
                          color: color.withOpacity(0.5),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Premium card with glassmorphism
class GlassCard extends StatelessWidget {
  final Widget child;
  final NguHanhFaction? faction;
  final GlassConfig? config;
  final double? width;
  final double? height;
  final bool animate;

  const GlassCard({
    super.key,
    required this.child,
    this.faction,
    this.config,
    this.width,
    this.height,
    this.animate = true,
  });

  @override
  Widget build(BuildContext context) {
    final glassConfig = config ?? 
        (faction != null ? GlassConfig.faction(faction!) : GlassConfig.dark);

    return GlassContainer(
      config: glassConfig,
      width: width,
      height: height,
      animate: animate,
      child: child,
    );
  }
}

/// Premium HUD panel
class GlassHUDPanel extends StatelessWidget {
  final Widget child;
  final NguHanhFaction faction;
  final EdgeInsets? padding;
  final bool animate;

  const GlassHUDPanel({
    super.key,
    required this.child,
    required this.faction,
    this.padding,
    this.animate = true,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      faction: faction,
      config: GlassConfig(
        blur: 15.0,
        opacity: 0.12,
        borderOpacity: 0.4,
        borderRadius: 20.0,
        borderColor: NguHanhRegistry.get(faction).primaryColor,
        padding: padding ?? const EdgeInsets.all(16),
      ),
      animate: animate,
      child: child,
    );
  }
}

/// Premium notification system
class GlassNotification extends StatefulWidget {
  final String title;
  final String message;
  final NguHanhFaction? faction;
  final Duration duration;
  final VoidCallback? onTap;
  final bool autoDismiss;

  const GlassNotification({
    super.key,
    required this.title,
    required this.message,
    this.faction,
    this.duration = const Duration(seconds: 3),
    this.onTap,
    this.autoDismiss = true,
  });

  @override
  State<GlassNotification> createState() => _GlassNotificationState();
}

class _GlassNotificationState extends State<GlassNotification>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    ));

    _controller.forward();

    if (widget.autoDismiss) {
      Future.delayed(widget.duration, () {
        if (mounted) {
          _dismiss();
        }
      });
    }
  }

  void _dismiss() {
    _controller.reverse().then((_) {
      if (mounted) {
        // Remove from parent
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final factionData = widget.faction != null ? NguHanhRegistry.get(widget.faction!) : null;

    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: GlassContainer(
          config: widget.faction != null ? GlassConfig.faction(widget.faction!) : GlassConfig.dark,
          width: 300,
          onTap: widget.onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  if (widget.faction != null) ...[
                    Text(
                      factionData!.emoji,
                      style: const TextStyle(fontSize: 20),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      widget.title,
                      style: TextStyle(
                        color: factionData?.primaryColor ?? Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                widget.message,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
