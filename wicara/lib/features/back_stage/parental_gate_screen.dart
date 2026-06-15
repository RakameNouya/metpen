import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/typography.dart';
import '../../providers/settings_provider.dart';

class ParentalGateScreen extends ConsumerStatefulWidget {
  const ParentalGateScreen({super.key});

  @override
  ConsumerState<ParentalGateScreen> createState() =>
      _ParentalGateScreenState();
}

class _ParentalGateScreenState extends ConsumerState<ParentalGateScreen> {
  String _input = '';
  int _failures = 0;
  Timer? _cooldownTimer;
  int _cooldownRemaining = 0;
  String? _errorText;

  void _onDigit(String d) {
    if (_cooldownRemaining > 0) return;
    if (_input.length >= 4) return;
    setState(() {
      _input += d;
      _errorText = null;
    });
    if (_input.length == 4) {
      _checkPin();
    }
  }

  void _onDelete() {
    if (_cooldownRemaining > 0 || _input.isEmpty) return;
    setState(() => _input = _input.substring(0, _input.length - 1));
  }

  void _checkPin() {
    final ok = ref.read(settingsProvider.notifier).verifyPin(_input);
    if (ok) {
      context.go('/dashboard');
      return;
    }
    _failures++;
    setState(() {
      _input = '';
      _errorText = 'PIN salah. Coba lagi.';
    });
    if (_failures >= 3) {
      _startCooldown();
    }
  }

  void _startCooldown() {
    _failures = 0;
    setState(() {
      _cooldownRemaining = AppConstants.parentalGateCooldownSeconds;
      _errorText = null;
    });
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _cooldownRemaining--);
      if (_cooldownRemaining <= 0) t.cancel();
    });
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.gateBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close,
                        color: AppColors.gateText),
                    onPressed: () => context.go('/'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text('Akses Dashboard',
                  style: AppTextStyles.heading
                      .copyWith(color: AppColors.gateText)),
              const SizedBox(height: 6),
              Text('Masukkan PIN 4 digit',
                  style: AppTextStyles.body
                      .copyWith(color: AppColors.gateText.withOpacity(0.7))),
              const SizedBox(height: 36),
              _buildDots(),
              const SizedBox(height: 16),
              if (_errorText != null)
                Text(_errorText!,
                    style: AppTextStyles.body
                        .copyWith(color: AppColors.warning)),
              if (_cooldownRemaining > 0)
                Text('Tunggu $_cooldownRemaining detik',
                    style: AppTextStyles.body
                        .copyWith(color: AppColors.warning)),
              const Spacer(),
              _buildKeypad(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (i) {
        final filled = i < _input.length;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 10),
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: filled ? AppColors.accent : Colors.transparent,
            border: Border.all(
                color: AppColors.gateText.withOpacity(0.7), width: 2),
            shape: BoxShape.circle,
          ),
        );
      }),
    );
  }

  Widget _buildKeypad() {
    final disabled = _cooldownRemaining > 0;
    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 3,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.4,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (var d = 1; d <= 9; d++) _keyDigit('$d', disabled),
        _keyEmpty(),
        _keyDigit('0', disabled),
        _keyBackspace(disabled),
      ],
    );
  }

  Widget _keyDigit(String d, bool disabled) {
    return Material(
      color: disabled
          ? AppColors.gateSurface.withOpacity(0.4)
          : AppColors.gateSurface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: disabled ? null : () => _onDigit(d),
        child: Center(
          child: Text(
            d,
            style: AppTextStyles.heading.copyWith(color: AppColors.gateText),
          ),
        ),
      ),
    );
  }

  Widget _keyBackspace(bool disabled) {
    return Material(
      color: disabled
          ? AppColors.gateSurface.withOpacity(0.4)
          : AppColors.gateSurface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: disabled ? null : _onDelete,
        child: const Center(
          child: Icon(Icons.backspace_outlined,
              color: AppColors.gateText, size: 26),
        ),
      ),
    );
  }

  Widget _keyEmpty() => const SizedBox.shrink();
}
