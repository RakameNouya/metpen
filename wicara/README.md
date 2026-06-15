# WICARA — Wahana Interaktif untuk Capaian Artikulasi

Aplikasi Flutter offline untuk membantu stimulasi bicara anak usia **2–5 tahun** dengan speech delay. WICARA dirancang sebagai *home-based assistive tool* — **bukan pengganti** terapis wicara atau dokter spesialis.

## Karakteristik Utama

- **Offline penuh.** Tidak ada koneksi internet, tidak ada cloud, tidak ada iklan/analytics. Semua data tinggal di perangkat.
- **Dual-layered navigation.** Layar anak (Front-Stage) langsung tanpa login; Dashboard orang tua (Back-Stage) di balik Parental Gate (PIN 4 digit, default `1234`).
- **Low-arousal design.** Palet pastel earthy, font Nunito, button minimal 80% lebar layar, animasi ≤ 300 ms, tidak ada game-over / countdown / score reduction.
- **Phoneme detection on-device.** Threshold-based RMS + frequency analysis di isolate terpisah (tidak block UI thread).
- **Graceful Exit / SOS.** Auto-trigger 15 menit (AAP screen-time) atau manual via tombol bulan sabit, dengan animasi Jerapah Tidur dan handoff ke pengasuh lansia.

## Persyaratan

- Flutter 3.x (Dart 3.4+)
- Android min SDK 21, target RAM >= 3 GB
- Microphone & front camera (CAMERA permission opsional, RECORD_AUDIO wajib)

## Setup

```bash
flutter pub get
flutter run
```

Saat pertama kali run, aplikasi akan meminta permission **Mikrofon** dan **Kamera**. Menolak Kamera tetap aman — PiP hanya fitur opsional.

## Struktur Folder

```
lib/
├── main.dart
├── app/                         # MaterialApp + GoRouter
├── core/
│   ├── theme/                   # AppColors, AppTextStyles, ThemeData
│   ├── constants/               # AppConstants
│   └── utils/                   # AudioUtils (TTS)
├── features/
│   ├── splash/                  # SplashScreen
│   ├── onboarding/              # 3-page intro + nama anak
│   ├── front_stage/             # TherapyScreen, SyllableDrill, Giraffe, PiP, GracefulExit
│   ├── phoneme_detector/        # PhonemeDetector (isolate)
│   ├── back_stage/              # ParentalGate, Dashboard, ProgressChart
│   └── intergenerational_handoff/  # Layar lansia (28pt+, max 3 tap)
├── models/                      # SessionLog (Hive), Syllable, ProgressEntry
└── providers/                   # Riverpod: session, progress, settings
```

## Suku Kata Starter Pack

| Level | Suku Kata                                              |
| ----- | ------------------------------------------------------ |
| 1     | A (api), I (ikan), U (ulat), E (ember), O (obat)       |
| 2     | MA (mata), PA (pagi), BA (baju), NA (nama), DA (dada)  |
| 3     | MAMA, PAPA, BUKU, BOLA, MANA                            |

## Alur Penggunaan

1. **Splash** (2 detik) → Onboarding (sekali) → **Therapy Screen**
2. Tap **"Bantu Jerapah!"** → **Syllable Drill** (3 drill per sesi, masing-masing rekam 3 detik)
3. Selesai → reward → kembali ke Therapy
4. Tap ikon bulan sabit (kiri atas) atau 15 menit otomatis → **Graceful Exit**
5. Tombol **"Cerita ke Bunda/Ayah!"** → **Handoff** (font 28pt, untuk pengasuh lansia)
6. Tombol **"Lihat Laporan"** → **Parental Gate** (PIN 1234) → **Dashboard**

## Catatan Penting

> **WICARA adalah instrumen bantu, BUKAN diagnosis.** Jika anak menunjukkan tanda-tanda speech delay yang signifikan, konsultasikan ke dokter anak atau terapis wicara berlisensi.

- Semua text UI dalam Bahasa Indonesia baku.
- Data sesi disimpan max **90 hari** di Hive box `sessions`, kemudian di-prune otomatis.
- PIN default `1234` — sebaiknya diganti orang tua di Dashboard → Pengaturan.

## License

Internal / educational use. Tidak untuk publikasi pub.dev.
