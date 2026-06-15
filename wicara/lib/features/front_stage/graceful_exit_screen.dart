import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/typography.dart';
import '../../core/utils/audio_utils.dart';
import '../../providers/settings_provider.dart';
import 'giraffe_character.dart';

class GracefulExitScreen extends ConsumerStatefulWidget {
  final String reason;
  const GracefulExitScreen({super.key, this.reason = 'sos'});

  @override
  ConsumerState<GracefulExitScreen> createState() =>
      _GracefulExitScreenState();
}

class _GracefulExitScreenState extends ConsumerState<GracefulExitScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _dimController;

  @override
  void initState() {
    super.initState();
    _dimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await AudioUtils.speak(
          'Jerapah mau istirahat dulu. Sampai jumpa besok ya!');
    });
  }

  @override
  void dispose() {
    _dimController.dispose();
    AudioUtils.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final childName = ref.watch(settingsProvider).childName;
    return Scaffold(
      backgroundColor: AppColors.exitNight,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _dimController,
          builder: (context, child) {
            return Opacity(
              opacity: _dimController.value,
              child: child,
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              children: [
                const SizedBox(height: 32),
                Text('🌙', style: TextStyle(fontSize: 56)),
                const SizedBox(height: 16),
                Text(
                  'Sesi Selesai!',
                  style: AppTextStyles.heading,
                ),
                const SizedBox(height: 8),
                Text(
                  '$childName sudah hebat hari ini!',
                  style: AppTextStyles.body,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                const GiraffeCharacter(
                  state: GiraffeState.sleeping,
                  size: 240,
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                    ),
                    onPressed: () => context.go('/handoff'),
                    child: const Text('Cerita ke Bunda/Ayah!'),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => context.go('/'),
                    child: Text(
                      'Kembali',
                      style: AppTextStyles.body,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
