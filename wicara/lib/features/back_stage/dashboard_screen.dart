import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/typography.dart';
import '../../models/session_log.dart';
import '../../providers/progress_provider.dart';
import '../../providers/settings_provider.dart';
import 'progress_chart.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final childName = ref.watch(settingsProvider).childName;
    final weekly = ref.watch(weeklyProgressProvider);
    final stats = ref.watch(progressStatsProvider);
    final sessions = ref.watch(allSessionsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.home_outlined),
          onPressed: () => context.go('/'),
        ),
        title: Text('Laporan $childName'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => _openSettings(context, ref),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _StatRow(stats: stats),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Progres 7 Hari Terakhir',
                      style: AppTextStyles.subheading),
                  const SizedBox(height: 8),
                  Text('Bar terang = berhasil, bayangan = total drill',
                      style: AppTextStyles.caption),
                  const SizedBox(height: 16),
                  WeeklyProgressChart(entries: weekly),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text('Riwayat Sesi',
                    style: AppTextStyles.subheading),
              ),
              TextButton.icon(
                icon: const Icon(Icons.share_outlined,
                    color: AppColors.text),
                label: Text('Bagikan',
                    style: AppTextStyles.body),
                onPressed: () => _exportSummary(context, ref),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (sessions.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'Belum ada sesi tercatat.\nMulai sesi pertama dengan menekan tombol Home.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMuted,
                ),
              ),
            )
          else
            ...sessions.take(20).map(_SessionTile.new),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.empathetic.withOpacity(0.6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'WICARA adalah instrumen bantu stimulasi bicara, BUKAN pengganti konsultasi dokter atau terapis wicara.',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.text,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  void _openSettings(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _SettingsSheet(),
    );
  }

  Future<void> _exportSummary(BuildContext context, WidgetRef ref) async {
    final childName = ref.read(settingsProvider).childName;
    final stats = ref.read(progressStatsProvider);
    final logs = ref.read(allSessionsProvider);

    final buffer = StringBuffer()
      ..writeln('Laporan WICARA — $childName')
      ..writeln('Tanggal: ${_today()}')
      ..writeln('')
      ..writeln('Total sesi: ${stats.totalSessions}')
      ..writeln('Total durasi: ${stats.formattedDuration}')
      ..writeln(
          'Drill berhasil: ${stats.totalSuccessDrills} dari ${stats.totalDrills}')
      ..writeln(
          'Suku kata dilatih: ${stats.syllablesMastered.join(", ")}')
      ..writeln('')
      ..writeln('5 sesi terakhir:');
    for (final s in logs.take(5)) {
      buffer.writeln(
          '- ${_formatDate(s.date)}: ${s.successDrills}/${s.totalDrills} drill, '
          '${(s.durationSeconds / 60).toStringAsFixed(1)} mnt');
    }
    buffer
      ..writeln('')
      ..writeln('(WICARA — instrumen bantu, bukan diagnosis medis)');

    await Share.share(buffer.toString(),
        subject: 'Laporan WICARA $childName');
  }

  String _today() {
    final d = DateTime.now();
    return _formatDate(d);
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
}

class _StatRow extends StatelessWidget {
  final ProgressStats stats;
  const _StatRow({required this.stats});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            label: 'Total Sesi',
            value: stats.totalSessions.toString(),
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatCard(
            label: 'Total Durasi',
            value: stats.formattedDuration,
            color: AppColors.secondary,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatCard(
            label: 'Suku Kata',
            value: stats.syllablesMastered.length.toString(),
            color: AppColors.accent,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.25),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(value,
              style: AppTextStyles.heading.copyWith(fontSize: 26)),
          const SizedBox(height: 4),
          Text(label,
              style: AppTextStyles.caption,
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _SessionTile extends StatelessWidget {
  final SessionLog log;
  const _SessionTile(this.log);

  @override
  Widget build(BuildContext context) {
    final mins = (log.durationSeconds / 60).toStringAsFixed(1);
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withOpacity(0.3),
          child: const Icon(Icons.event_note, color: AppColors.text),
        ),
        title: Text(
            '${log.date.day}/${log.date.month}/${log.date.year}'
            ' • $mins menit',
            style: AppTextStyles.body),
        subtitle: Text(
          '${log.successDrills}/${log.totalDrills} drill • '
          '${log.syllablesPracticed.join(", ")}',
          style: AppTextStyles.caption,
        ),
        trailing: _exitChip(log.exitType),
      ),
    );
  }

  Widget _exitChip(String type) {
    Color c;
    String label;
    switch (type) {
      case 'graceful':
        c = AppColors.accent;
        label = 'Tenang';
        break;
      case 'timeout':
        c = AppColors.warning;
        label = 'Batas';
        break;
      default:
        c = AppColors.divider;
        label = 'Manual';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: c.withOpacity(0.4),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label, style: AppTextStyles.caption),
    );
  }
}

class _SettingsSheet extends ConsumerStatefulWidget {
  const _SettingsSheet();

  @override
  ConsumerState<_SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends ConsumerState<_SettingsSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _pinCtrl;

  @override
  void initState() {
    super.initState();
    final s = ref.read(settingsProvider);
    _nameCtrl = TextEditingController(text: s.childName);
    _pinCtrl = TextEditingController(text: s.pin);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: 24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Pengaturan', style: AppTextStyles.subheading),
          const SizedBox(height: 16),
          Text('Nama Anak', style: AppTextStyles.body),
          const SizedBox(height: 4),
          TextField(
            controller: _nameCtrl,
            style: AppTextStyles.body,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: 'Misal: Kian',
            ),
          ),
          const SizedBox(height: 16),
          Text('PIN (4 digit)', style: AppTextStyles.body),
          const SizedBox(height: 4),
          TextField(
            controller: _pinCtrl,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 4,
            style: AppTextStyles.body,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              counterText: '',
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                final notifier = ref.read(settingsProvider.notifier);
                await notifier.setChildName(_nameCtrl.text.trim().isEmpty
                    ? 'Anak'
                    : _nameCtrl.text.trim());
                if (_pinCtrl.text.length == 4) {
                  await notifier.setPin(_pinCtrl.text);
                }
                if (mounted) Navigator.pop(context);
              },
              child: const Text('Simpan'),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => _confirmReset(context, ref),
              child: Text('Hapus Semua Data',
                  style: AppTextStyles.body),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmReset(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus semua data?',
            style: AppTextStyles.subheading),
        content: Text(
            'Riwayat sesi akan dihapus permanen. Tindakan ini tidak dapat dibatalkan.',
            style: AppTextStyles.body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final box =
                  Hive.box<SessionLog>(AppConstants.sessionsBoxName);
              await box.clear();
              ref.invalidate(allSessionsProvider);
              if (ctx.mounted) Navigator.pop(ctx);
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}
