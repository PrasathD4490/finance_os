import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/time_greeting.dart';
import '../../../../core/widgets/fos_ui.dart';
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

class _MpinPageState extends State<MpinPage> {
  final MpinService _mpin = MpinService.instance;
  String _pin = '';
  String _confirmPin = '';
  String _currentPin = '';
  bool _confirming = false;
  bool _awaitingNew = false;
  String? _error;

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
        return 'Enter your 4-digit MPIN to unlock FinanceOS';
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
    setState(() {
      _error = null;
      _pin = _pin.substring(0, _pin.length - 1);
    });
  }

  Future<void> _submit() async {
    final pin = _pin;

    try {
      switch (widget.mode) {
        case MpinMode.unlock:
          if (_mpin.tryUnlock(pin)) {
            widget.onSuccess?.call();
          } else {
            setState(() {
              _error = 'Incorrect MPIN';
              _pin = '';
            });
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
              _error = 'MPINs do not match';
              _confirming = false;
              _confirmPin = '';
              _pin = '';
            });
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
              setState(() {
                _error = 'Incorrect MPIN';
                _pin = '';
              });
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
              _error = 'MPINs do not match';
              _confirming = false;
              _confirmPin = '';
              _pin = '';
            });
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
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _pin = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? const [AppColors.darkCanvas, AppColors.inkSoft]
                : const [AppColors.mist, AppColors.cream, Color(0xFFE8F0EA)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'FinanceOS',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: isDark ? AppColors.brass : AppColors.ink,
                    ),
                  ),
                ),
                if (widget.mode == MpinMode.unlock) ...[
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      TimeGreeting.subtitle(),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: isDark ? AppColors.darkMuted : AppColors.muted,
                      ),
                    ),
                  ),
                ],
                const Spacer(),
                Text(_title, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(
                  _subtitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark ? AppColors.darkMuted : AppColors.muted,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(4, (i) {
                    final filled = i < _pin.length;
                    return Container(
                      width: 14,
                      height: 14,
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: filled
                            ? AppColors.brass
                            : Colors.transparent,
                        border: Border.all(
                          color: filled
                              ? AppColors.brass
                              : (isDark ? AppColors.darkLine : AppColors.line),
                          width: 2,
                        ),
                      ),
                    );
                  }),
                ),
                if (_error != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    _error!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.coral,
                    ),
                  ),
                ],
                const Spacer(),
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
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: row.map((key) {
              if (key.isEmpty) {
                return const Expanded(child: SizedBox());
              }
              final isBack = key == '⌫';
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: FosSurface(
                    onTap: () {
                      if (isBack) {
                        onBackspace();
                      } else {
                        onDigit(key);
                      }
                    },
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    child: Center(
                      child: isBack
                          ? const Icon(Icons.backspace_outlined)
                          : Text(
                              key,
                              style: Theme.of(context).textTheme.headlineSmall,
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
