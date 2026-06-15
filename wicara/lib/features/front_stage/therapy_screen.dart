import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/typography.dart';
import '../../core/utils/audio_utils.dart';
import '../../models/session_log.dart';
import '../../providers/session_provider.dart';
import '../../providers/settings_provider.dart';
import 'giraffe_character.dart';
import 'pip_camera_widget.dart';

class TherapyScreen extends ConsumerStatefulWidget {
  const TherapyScreen({super.key});

  @override
  ConsumerState<TherapyScreen> createState() => _TherapyScreenState();
}

class _TherapyScreenState extends ConsumerState<TherapyScreen> {
  GiraffeState _giraffe = GiraffeState.idle;
  bool _pipVisible = false;
  Timer? _sessionTimeoutTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(sessionProvider.notifier).start();
      _scheduleSessionTimeout();
      AudioUtils.speak('Halo! Ayo kita bantu Jerapah belajar bicara.');
    });
  }

  void _scheduleSessionTimeout() {
    _sessionTimeoutTimer?.cancel();
    _sessionTimeoutTimer = Timer(
      const Duration(minutes: AppConstants.maxSessionMinutes),
      _onSessionTimeout,
    );
  }

  Future<void> _onSessionTimeout() async {
    if (!mounted) return;
    await ref.read(sessionProvider.notifier).end(exitType: ExitType.timeout);
    if (!mounted) return;
    context.go('/graceful-exit?reason=timeout');
  }

  @override
  void dispose() {
    _sessionTimeoutTimer?.cancel();
    AudioUtils.stop();
    super.dispose();
  }

  Future<void> _onPlay() async {
    setState(() => _giraffe = GiraffeState.listening);
    await AudioUtils.speak('Ayo, ucapkan kata dengan Jerapah!');
    if (!mounted) return;
    final result = await context.push<bool>('/drill');
    if (!mounted) return;
    setState(() {
      _giraffe = result == true ? GiraffeState.success : GiraffeState.idle;
    });
  }

  Future<void> _onSosTap() async {
    await ref.read(sessionProvider.notifier).end(exitType: ExitType.graceful);
    if (!mounted) return;
    context.go('/graceful-exit?reason=sos');
  }

  @override
  Widget build(BuildContext context) {
    final childName = ref.watch(settingsProvider).childName;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: Column(
                children: [
                  const SizedBox(height: 24),
                  Text(
                    'Halo, $childName!',
                    style: AppTextStyles.heading,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Ayo bantu Jerapah belajar bicara',
                    style: AppTextStyles.bodyMuted,
                    textAlign: TextAlign.center,
                  ),
                  const Spacer(),
                  GiraffeCharacter(state: _giraffe, size: 260),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _onPlay,
                        child: const Text('Bantu Jerapah!'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                ],
              ),
            ),
            Positioned(
              top: 12,
              left: 12,
              child: _SosButton(onTap: _onSosTap),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: PipCameraWidget(
                visible: _pipVisible,
                onToggle: () => setState(() => _pipVisible = !_pipVisible),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SosButton extends StatelessWidget {
  final VoidCallback onTap;
  const _SosButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: AppColors.accent.withOpacity(0.22),
          borderRadius: BorderRadius.circular(30),
        ),
        child: const Icon(
          Icons.nightlight_round,
          color: AppColors.text,
          size: 26,
        ),
      ),
    );
  }
}
