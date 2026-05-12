import 'package:flutter/material.dart';

const _deepBlue = Color(0xFF064C86);
const _electricBlue = Color(0xFF168DFF);

Route<T> bluePageRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 440),
    reverseTransitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return _BlueTransitionSurface(
        animation: animation,
        secondaryAnimation: secondaryAnimation,
        child: child,
      );
    },
  );
}

class BluePageTransitionsBuilder extends PageTransitionsBuilder {
  const BluePageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (route.settings.name == Navigator.defaultRouteName) return child;
    return _BlueTransitionSurface(
      animation: animation,
      secondaryAnimation: secondaryAnimation,
      child: child,
    );
  }
}

class _BlueTransitionSurface extends StatelessWidget {
  final Animation<double> animation;
  final Animation<double> secondaryAnimation;
  final Widget child;

  const _BlueTransitionSurface({
    required this.animation,
    required this.secondaryAnimation,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final entrance = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutQuart,
      reverseCurve: Curves.easeInQuart,
    );
    final outgoing = CurvedAnimation(
      parent: secondaryAnimation,
      curve: Curves.easeOutQuart,
    );

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [_deepBlue, _electricBlue],
        ),
      ),
      child: FadeTransition(
        opacity: Tween<double>(begin: 1, end: 0.72).animate(outgoing),
        child: ScaleTransition(
          scale: Tween<double>(begin: 1, end: 0.965).animate(outgoing),
          child: FadeTransition(
            opacity: Tween<double>(begin: 0, end: 1).animate(entrance),
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.94, end: 1).animate(entrance),
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.035),
                  end: Offset.zero,
                ).animate(entrance),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
