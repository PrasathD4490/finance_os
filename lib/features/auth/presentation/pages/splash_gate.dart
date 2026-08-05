import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Short branded intro after native splash — glow + mark, then hands off.
class SplashGate extends StatefulWidget {
  final Widget child;
  final Duration hold;

  const SplashGate({
    super.key,
    required this.child,
    this.hold = const Duration(milliseconds: 1400),
  });

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;
  late final Animation<double> _glow;
  late final Animation<double> _fade;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.72, end: 1.08)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 55,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.08, end: 1.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 45,
      ),
    ]).animate(_ctrl);
    _glow = Tween<double>(begin: 0.15, end: 0.55).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
    _fade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
      ),
    );
    _ctrl.forward();
    Future<void>.delayed(widget.hold, () {
      if (mounted) setState(() => _done = true);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_done) return widget.child;

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.ink,
              Color(0xFF132E27),
              AppColors.inkSoft,
            ],
          ),
        ),
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (context, _) {
            return Center(
              child: Opacity(
                opacity: _fade.value,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Transform.scale(
                      scale: _scale.value,
                      child: Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.brass.withValues(alpha: 0.22),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.brass
                                  .withValues(alpha: _glow.value),
                              blurRadius: 36,
                              spreadRadius: 4,
                            ),
                          ],
                          border: Border.all(
                            color: AppColors.brass.withValues(alpha: 0.85),
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.account_balance_rounded,
                          color: AppColors.brass,
                          size: 42,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      'FinanceOS',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            color: Colors.white,
                            letterSpacing: -0.5,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Private money, clear view',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white70,
                          ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
