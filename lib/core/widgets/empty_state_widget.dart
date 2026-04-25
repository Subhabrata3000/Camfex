import 'package:flutter/material.dart';

/// Premium empty state widget with a gentle pulsing icon animation.
/// Factory constructors provide consistent messaging across the app.
class EmptyStateWidget extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? action;

  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.action,
  });

  /// No photographers found in the current search / location
  factory EmptyStateWidget.noPhotographers() => const EmptyStateWidget(
        icon: Icons.camera_alt_outlined,
        title: 'No Photographers Found',
        subtitle:
            'Try adjusting your filters or searching a different location.',
      );

  /// No bookings yet
  factory EmptyStateWidget.noBookings() => const EmptyStateWidget(
        icon: Icons.event_busy_outlined,
        title: 'No Bookings Yet',
        subtitle: 'Your confirmed bookings will appear here.',
      );

  /// No packages created (vendor)
  factory EmptyStateWidget.noPackages() => const EmptyStateWidget(
        icon: Icons.inventory_2_outlined,
        title: 'No Packages Created',
        subtitle:
            'Create your first service package to start receiving bookings.',
      );

  /// No Instagram posts
  factory EmptyStateWidget.noInstagram() => const EmptyStateWidget(
        icon: Icons.photo_library_outlined,
        title: 'No Instagram Posts',
        subtitle: 'This photographer hasn\'t connected their Instagram yet.',
      );

  /// No chat messages
  factory EmptyStateWidget.noMessages() => const EmptyStateWidget(
        icon: Icons.chat_bubble_outline_rounded,
        title: 'No Messages',
        subtitle: 'Start a conversation to connect with photographers.',
      );

  @override
  State<EmptyStateWidget> createState() => _EmptyStateWidgetState();
}

class _EmptyStateWidgetState extends State<EmptyStateWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _scaleAnim = Tween<double>(begin: 0.92, end: 1.08).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Pulsing icon container
              AnimatedBuilder(
                animation: _scaleAnim,
                builder: (_, child) => Transform.scale(
                  scale: _scaleAnim.value,
                  child: child,
                ),
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDE9FE),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF8B5CF6).withOpacity(0.12),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Icon(widget.icon,
                      color: const Color(0xFF8B5CF6), size: 34),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A0A2E),
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF9D8EC4),
                  height: 1.5,
                ),
              ),
              if (widget.action != null) ...[
                const SizedBox(height: 28),
                widget.action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Minimal AnimatedBuilder that wraps AnimatedWidget pattern.
class AnimatedBuilder extends StatelessWidget {
  final Animation<double> animation;
  final Widget Function(BuildContext, Widget?) builder;
  final Widget? child;

  const AnimatedBuilder({
    super.key,
    required this.animation,
    required this.builder,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return _AnimBuilder(animation: animation, builder: builder, child: child);
  }
}

class _AnimBuilder extends AnimatedWidget {
  final Widget Function(BuildContext, Widget?) builder;
  final Widget? child;

  const _AnimBuilder({
    required Animation<double> animation,
    required this.builder,
    this.child,
  }) : super(listenable: animation);

  @override
  Widget build(BuildContext context) => builder(context, child);
}
