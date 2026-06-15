import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/typography.dart';
import '../../core/utils/audio_utils.dart';
import '../../models/syllable.dart';
import '../../providers/session_provider.dart';
import '../phoneme_detector/phoneme_detector.dart';
import '../phoneme_detector/phoneme_result.dart';
import 'giraffe_character.dart';

enum _DrillPhase { intro, listening, processing, success, fail, rewardSummary }

class SyllableDrillScreen extends ConsumerStatefulWidget {
  const SyllableDrillScreen({super.key});

  @override
  ConsumerState<SyllableDrillScreen> createState() =>
      _SyllableDrillScreenState();
}

class _SyllableDrillScreenState extends ConsumerState<SyllableDrillScreen>
    with TickerProviderStateMixin {
  final AudioRecorder _recorder = AudioRecorder();
  final List<Syllable> _drillQueue = [];
  int _index = 0;
  int _attemptsForCurrent = 0;
  int _successCount = 0;

  _DrillPhase _phase = _DrillPhase.intro;
  GiraffeState _giraffe = GiraffeState.idle;

  late final AnimationController _starController;
  Timer? _recordingTimer;

  @override
  void initState() {
    super.initState();
    final pool = SyllableLibrary.level2.toList()..shuffle(math.Random());
    _drillQueue.addAll(pool.take(AppConstants.maxDrillsPerSession));
    _starController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _startNextDrill());
  }

  @override
  void dispose() {
    _recordingTimer?.cancel();
    _starController.dispose();
    _recorder.dispose();
    AudioUtils.stop();
    super.dispose();
  }

  Syllable? get _current =>
      _index < _drillQueue.length ? _drillQueue[_index] : null;

  Future<void> _startNextDrill() async {
    final cur = _current;
    if (cur == null) {
      setState(() => _phase = _DrillPhase.rewardSummary);
      await AudioUtils.speak('Hebat sekali! Latihan selesai.');
      return;
    }
    setState(() {
      _phase = _DrillPhase.intro;
      _giraffe = GiraffeState.idle;
    });
    await AudioUtils.speak('${cur.audioLabel}. Coba ucapkan ${cur.audioLabel}.');
    if (!mounted) return;
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    await _startRecording();
  }

  Future<void> _startRecording() async {
    setState(() {
      _phase = _DrillPhase.listening;
      _giraffe = GiraffeState.listening;
    });

    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) {
      _onFail();
      return;
    }

    final dir = await getTemporaryDirectory();
    final path =
        '${dir.path}/wicara_drill_${DateTime.now().millisecondsSinceEpoch}.wav';
    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.wav,
        sampleRate: 16000,
        numChannels: 1,
      ),
      path: path,
    );

    _recordingTimer = Timer(
      const Duration(seconds: AppConstants.drillRecordingSeconds),
      () => _finishRecording(path),
    );
  }

  Future<void> _finishRecording(String expectedPath) async {
    setState(() => _phase = _DrillPhase.processing);

    final path = await _recorder.stop();
    final actualPath = path ?? expectedPath;
    if (!File(actualPath).existsSync()) {
      _onFail();
      return;
    }
    final target = _current?.text ?? '';
    final result = await PhonemeDetector.detectFromFile(
      filePath: actualPath,
      targetSyllable: target,
    );

    try {
      File(actualPath).deleteSync();
    } catch (_) {}

    if (!mounted) return;
    if (result.isValid) {
      _onSuccess(result);
    } else {
      _onFail();
    }
  }

  Future<void> _onSuccess(PhonemeResult result) async {
    _successCount++;
    ref.read(sessionProvider.notifier).recordDrill(
          success: true,
          syllable: _current?.text ?? '',
        );
    setState(() {
      _phase = _DrillPhase.success;
      _giraffe = GiraffeState.success;
    });
    _starController.forward(from: 0);
    await AudioUtils.speak('Hebat! Kamu berhasil!');
    if (!mounted) return;
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    _index++;
    _attemptsForCurrent = 0;
    await _startNextDrill();
  }

  Future<void> _onFail() async {
    _attemptsForCurrent++;
    ref.read(sessionProvider.notifier).recordDrill(
          success: false,
          syllable: _current?.text ?? '',
        );
    setState(() {
      _phase = _DrillPhase.fail;
      _giraffe = GiraffeState.empathetic;
    });
    await AudioUtils.speak('Hampir! Coba lagi ya!');
    if (!mounted) return;
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;

    if (_attemptsForCurrent >= AppConstants.maxDrillsPerSession) {
      _index++;
      _attemptsForCurrent = 0;
    }
    await _startNextDrill();
  }

  void _finishSession() {
    final hadSuccess = _successCount > 0;
    context.pop(hadSuccess);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: _phase == _DrillPhase.rewardSummary
            ? _buildReward()
            : _buildDrill(),
      ),
    );
  }

  Widget _buildDrill() {
    final cur = _current;
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new,
                        color: AppColors.text),
                    onPressed: () => context.pop(false),
                  ),
                  const Spacer(),
                  _buildProgressDots(),
                  const Spacer(),
                  const SizedBox(width: 48),
                ],
              ),
              const Spacer(),
              if (cur != null) ...[
                Text(cur.imageEmoji, style: const TextStyle(fontSize: 84)),
                const SizedBox(height: 8),
                Text(cur.hintWord, style: AppTextStyles.bodyMuted),
                const SizedBox(height: 12),
                Text(cur.text, style: AppTextStyles.giantSyllable),
              ],
              const SizedBox(height: 24),
              GiraffeCharacter(state: _giraffe, size: 180),
              const SizedBox(height: 24),
              _buildPhaseHint(),
              const Spacer(),
              const SizedBox(height: 24),
            ],
          ),
        ),
        if (_phase == _DrillPhase.success)
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _starController,
                builder: (context, _) {
                  return CustomPaint(
                    painter: _StarBurstPainter(progress: _starController.value),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildProgressDots() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(_drillQueue.length, (i) {
        final done = i < _index;
        final current = i == _index;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: done
                ? AppColors.primary
                : current
                    ? AppColors.secondary
                    : AppColors.divider,
            shape: BoxShape.circle,
          ),
        );
      }),
    );
  }

  Widget _buildPhaseHint() {
    switch (_phase) {
      case _DrillPhase.intro:
        return Text('Dengarkan Jerapah dulu...',
            style: AppTextStyles.bodyMuted);
      case _DrillPhase.listening:
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: const BoxDecoration(
                color: AppColors.accent,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text('Sekarang giliranmu! Ucapkan!',
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w700,
                )),
          ],
        );
      case _DrillPhase.processing:
        return Text('Memeriksa...', style: AppTextStyles.bodyMuted);
      case _DrillPhase.success:
        return Text('Bagus sekali!',
            style: AppTextStyles.subheading
                .copyWith(color: AppColors.success));
      case _DrillPhase.fail:
        return Text('Hampir berhasil!',
            style: AppTextStyles.body
                .copyWith(color: AppColors.text));
      case _DrillPhase.rewardSummary:
        return const SizedBox.shrink();
    }
  }

  Widget _buildReward() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 40),
          Text('🎉', style: TextStyle(fontSize: 80)),
          const SizedBox(height: 12),
          Text('Hebat sekali!', style: AppTextStyles.heading),
          const SizedBox(height: 8),
          Text(
            'Kamu menyelesaikan $_successCount dari ${_drillQueue.length} latihan',
            style: AppTextStyles.body,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          const GiraffeCharacter(state: GiraffeState.success, size: 220),
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            children: List.generate(_successCount, (i) {
              return const Icon(Icons.star_rounded,
                  color: AppColors.secondary, size: 48);
            }),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _finishSession,
              child: const Text('Selesai'),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _StarBurstPainter extends CustomPainter {
  final double progress;
  _StarBurstPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final center = Offset(size.width / 2, size.height * 0.45);
    final maxRadius = size.width * 0.45;
    final opacity = (1 - progress).clamp(0.0, 1.0);
    final radius = maxRadius * progress;

    final paint = Paint()
      ..color = AppColors.secondary.withOpacity(opacity);

    for (int i = 0; i < 8; i++) {
      final angle = (i / 8) * 2 * math.pi;
      final pos = center +
          Offset(math.cos(angle) * radius, math.sin(angle) * radius);
      _drawStar(canvas, pos, 18 + progress * 8, paint);
    }
  }

  void _drawStar(Canvas canvas, Offset center, double size, Paint paint) {
    final path = Path();
    for (int i = 0; i < 10; i++) {
      final angle = (i / 10) * 2 * math.pi - math.pi / 2;
      final r = i.isEven ? size : size * 0.45;
      final p = center + Offset(math.cos(angle) * r, math.sin(angle) * r);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _StarBurstPainter old) =>
      old.progress != progress;
}
