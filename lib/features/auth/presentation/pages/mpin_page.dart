import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/time_greeting.dart';
import '../../../../services/auth_service.dart';
import '../../../../services/mpin_service.dart';

enum MpinMode { unlock, setup, change }

class MpinPage extends StatefulWidget {
  final MpinMode mode;
  final VoidCallback? onSuccess;

  const MpinPage({
    super.key,
    this.mode = MpinMode.unlock,
    this.onSuccess,
  });

  @override
  State<MpinPage> createState() => _MpinPageState();
}

class _MpinPageState extends State<MpinPage>
    with SingleTickerProviderStateMixin {
  final MpinService _mpin = MpinService.instance;
  String _pin = '';
  String _confirmPin = '';
  String _currentPin = '';
  bool _confirming = false;
  bool _awaitingNew = false;
  String? _error;
  late final AnimationController _shake;

  @override
  void initState() {
    super.initState();
    _shake = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  String get _title {
    switch (widget.mode) {
      case MpinMode.unlock:
        return TimeGreeting.fromNow();
      case MpinMode.setup:
        return _confirming ? 'Confirm MPIN' : 'Create MPIN';
      case MpinMode.change:
        if (!_awaitingNew) return 'Enter current MPIN';
        return _confirming ? 'Confirm new MPIN' : 'Enter new MPIN';
    }
  }

  String get _subtitle {
    switch (widget.mode) {
      case MpinMode.unlock:
        final name = AuthService().greetingName;
        return 'Welcome back, $name — enter your 4-digit MPIN';
      case MpinMode.setup:
        return _confirming
            ? 'Re-enter the same 4 digits'
            : 'Quick unlock for this device after sign-in';
      case MpinMode.change:
        if (!_awaitingNew) return 'Verify your current MPIN first';
        return _confirming
            ? 'Re-enter the new MPIN'
            : 'Choose a new 4-digit MPIN';
    }
  }

  void _onDigit(String digit) {
    HapticFeedback.selectionClick();
    setState(() {
      _error = null;
      if (_pin.length < 4) {
        _pin += digit;
      }
    });
    if (_pin.length == 4) {
      Future.delayed(const Duration(milliseconds: 80), _submit);
    }
  }

  void _onBackspace() {
    if (_pin.isEmpty) return;
    HapticFeedback.lightImpact();
    setState(() {
      _error = null;
      _pin = _pin.substring(0, _pin.length - 1);
    });
  }

  Future<void> _fail(String message) async {
    HapticFeedback.heavyImpact();
    setState(() {
      _error = message;
      _pin = '';
    });
    await _shake.forward(from: 0);
  }

  Future<void> _submit() async {
    final pin = _pin;

    try {
      switch (widget.mode) {
        case MpinMode.unlock:
          if (_mpin.tryUnlock(pin)) {
            widget.onSuccess?.call();
          } else {
            await _fail('Incorrect MPIN');
          }
          break;

        case MpinMode.setup:
          if (!_confirming) {
            setState(() {
              _confirmPin = pin;
              _confirming = true;
              _pin = '';
            });
            return;
          }
          if (pin != _confirmPin) {
            setState(() {
              _confirming = false;
              _confirmPin = '';
            });
            await _fail('MPINs do not match');
            return;
          }
          await _mpin.setMpin(pin);
          if (!mounted) return;
          widget.onSuccess?.call();
          if (Navigator.canPop(context)) Navigator.pop(context, true);
          break;

        case MpinMode.change:
          if (!_awaitingNew) {
            if (!_mpin.verify(pin)) {
              await _fail('Incorrect MPIN');
              return;
            }
            setState(() {
              _currentPin = pin;
              _awaitingNew = true;
              _pin = '';
            });
            return;
          }
          if (!_confirming) {
            setState(() {
              _confirmPin = pin;
              _confirming = true;
              _pin = '';
            });
            return;
          }
          if (pin != _confirmPin) {
            setState(() {
              _confirming = false;
              _confirmPin = '';
            });
            await _fail('MPINs do not match');
            return;
          }
          await _mpin.changeMpin(currentPin: _currentPin, newPin: pin);
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('MPIN updated')),
          );
          Navigator.pop(context, true);
          break;
      }
    } catch (e) {
      if (!mounted) return;
      await _fail(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shakeOffset = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -10), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -10, end: 10), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 10, end: -8), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -8, end: 0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shake, curve: Curves.easeInOut));

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.ink,
              Color(0xFF14352C),
              Color(0xFF0E241F),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.brass.withValues(alpha: 0.18),
                        border: Border.all(
                          color: AppColors.brass.withValues(alpha: 0.7),
                        ),
                      ),
                      child: const Icon(
                        Icons.account_balance_rounded,
                        color: AppColors.brass,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'FinanceOS',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const Spacer(flex: 2),
                Text(
                  _title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  _subtitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 36),
                AnimatedBuilder(
                  animation: shakeOffset,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(shakeOffset.value, 0),
                      child: child,
                    );
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(4, (i) {
                      final filled = i < _pin.length;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        width: filled ? 18 : 16,
                        height: filled ? 18 : 16,
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: filled
                              ? AppColors.brass
                              : Colors.white.withValues(alpha: 0.08),
                          border: Border.all(
                            color: filled
                                ? AppColors.brass
                                : Colors.white.withValues(alpha: 0.35),
                            width: 2,
                          ),
                          boxShadow: filled
                              ? [
                                  BoxShadow(
                                    color: AppColors.brass
                                        .withValues(alpha: 0.45),
                                    blurRadius: 12,
                                  ),
                                ]
                              : null,
                        ),
                      );
                    }),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    _error!,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: AppColors.coral,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const Spacer(flex: 3),
                _Keypad(
                  onDigit: _onDigit,
                  onBackspace: _onBackspace,
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Keypad extends StatelessWidget {
  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;

  const _Keypad({
    required this.onDigit,
    required this.onBackspace,
  });

  @override
  Widget build(BuildContext context) {
    final keys = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['', '0', '⌫'],
    ];

    return Column(
      children: keys.map((row) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: row.map((key) {
              if (key.isEmpty) {
                return const Expanded(child: SizedBox());
              }
              final isBack = key == '⌫';
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Material(
                    color: Colors.white.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(18),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        if (isBack) {
                          onBackspace();
                        } else {
                          onDigit(key);
                        }
                      },
                      child: SizedBox(
                        height: 64,
                        child: Center(
                          child: isBack
                              ? const Icon(
                                  Icons.backspace_outlined,
                                  color: Colors.white,
                                )
                              : Text(
                                  key,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(color: Colors.white),
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }
}
