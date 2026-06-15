import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/typography.dart';
import '../../providers/settings_provider.dart';
import '../front_stage/giraffe_character.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() =>
      _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  final _nameController = TextEditingController();
  int _page = 0;

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final notifier = ref.read(settingsProvider.notifier);
    final name = _nameController.text.trim();
    if (name.isNotEmpty) {
      await notifier.setChildName(name);
    }
    await notifier.markOnboarded();
    if (mounted) context.go('/therapy');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _page = i),
                children: [
                  _page1(),
                  _page2(),
                  _page3(),
                ],
              ),
            ),
            _buildDots(),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (_page < 2) {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                      );
                    } else {
                      _finish();
                    }
                  },
                  child: Text(_page < 2 ? 'Lanjut' : 'Mulai'),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _page1() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const GiraffeCharacter(size: 200),
            const SizedBox(height: 24),
            Text('Selamat datang!', style: AppTextStyles.heading),
            const SizedBox(height: 12),
            Text(
              'WICARA adalah teman Jerapah yang menemani anak '
              'usia 2–5 tahun melatih bicara di rumah.',
              textAlign: TextAlign.center,
              style: AppTextStyles.body,
            ),
          ],
        ),
      );

  Widget _page2() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.shield_outlined,
                size: 96, color: AppColors.primary),
            const SizedBox(height: 24),
            Text('Penting Diketahui', style: AppTextStyles.heading),
            const SizedBox(height: 12),
            Text(
              'WICARA adalah instrumen bantu, BUKAN pengganti '
              'konsultasi dokter atau terapis wicara.\n\n'
              'Semua data tersimpan di perangkat ini. '
              'Tidak ada koneksi internet, iklan, atau pelacakan.',
              textAlign: TextAlign.center,
              style: AppTextStyles.body,
            ),
          ],
        ),
      );

  Widget _page3() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Siapa nama anak Anda?',
                style: AppTextStyles.heading),
            const SizedBox(height: 24),
            TextField(
              controller: _nameController,
              style: AppTextStyles.body,
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                hintText: 'Misal: Kian',
                border: OutlineInputBorder(),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'PIN orang tua default: 1234\n(bisa diganti di Dashboard)',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMuted,
            ),
          ],
        ),
      );

  Widget _buildDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (i) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: i == _page ? 24 : 10,
          height: 10,
          decoration: BoxDecoration(
            color: i == _page ? AppColors.primary : AppColors.divider,
            borderRadius: BorderRadius.circular(5),
          ),
        );
      }),
    );
  }
}
