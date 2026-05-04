import 'package:batak/domain/models/card.dart';
import 'package:batak/ui/widgets/card_widget.dart';
import 'package:flutter/material.dart';

/// Animated card that slides from a source position to a target position.
class AnimatedCard extends StatefulWidget {
  final BatakCard? card;
  final bool faceUp;
  final Offset from;
  final Offset to;
  final Duration duration;
  final bool small;
  final VoidCallback? onAnimationComplete;

  const AnimatedCard({
    super.key,
    this.card,
    this.faceUp = true,
    required this.from,
    required this.to,
    this.duration = const Duration(milliseconds: 300),
    this.small = false,
    this.onAnimationComplete,
  });

  @override
  State<AnimatedCard> createState() => _AnimatedCardState();
}

class _AnimatedCardState extends State<AnimatedCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _position;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _position = Tween<Offset>(
      begin: widget.from,
      end: widget.to,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    ));

    _controller.forward().then((_) {
      widget.onAnimationComplete?.call();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _position,
      builder: (context, child) {
        return Transform.translate(
          offset: _position.value,
          child: child,
        );
      },
      child: CardWidget(
        card: widget.card,
        faceUp: widget.faceUp,
        small: widget.small,
      ),
    );
  }
}

/// A card that fades in with an optional scale animation.
class FadeInCard extends StatefulWidget {
  final BatakCard? card;
  final bool faceUp;
  final bool small;
  final bool highlighted;
  final Duration duration;
  final VoidCallback? onTap;

  const FadeInCard({
    super.key,
    this.card,
    this.faceUp = true,
    this.small = false,
    this.highlighted = false,
    this.duration = const Duration(milliseconds: 250),
    this.onTap,
  });

  @override
  State<FadeInCard> createState() => _FadeInCardState();
}

class _FadeInCardState extends State<FadeInCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _opacity = Tween<double>(begin: 0.0, end: 1.0).animate(_controller);
    _scale = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: ScaleTransition(
        scale: _scale,
        child: CardWidget(
          card: widget.card,
          faceUp: widget.faceUp,
          small: widget.small,
          highlighted: widget.highlighted,
          onTap: widget.onTap,
        ),
      ),
    );
  }
}

/// Replaces AnimatedBuilder (just an alias for AnimatedBuilder/AnimatedWidget).
class AnimatedBuilder extends AnimatedWidget {
  final Widget Function(BuildContext context, Widget? child) builder;
  final Widget? child;

  const AnimatedBuilder({
    super.key,
    required super.listenable,
    required this.builder,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return builder(context, child);
  }
}
