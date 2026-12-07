# Security Cat Mobile

Prototipe Flutter dari `PRD Security Cat - Mobile Edition (Android).md`, mengikuti
`ListKebutuhanHalaman.md` dan mock HTML awal (lokal, tidak ikut repo).

## Menjalankan

```
flutter pub get
flutter run -d chrome     # atau flutter run -d <device>
```

Versi web juga sudah dibangun di `build/web`:

```
php -S 127.0.0.1:8111 -t build/web
```

Login demo: email apa pun yang valid + password minimal 8 karakter.
Password `salah` memicu error kredensial seperti di mock.

## Struktur

| Path | Isi |
|---|---|
| `lib/main.dart` | Bootstrap: Hive, orientasi, tema, router |
| `lib/src/core/theme/clay.dart` | Token warna/radius/spacing/tipografi, background clay, dua tema |
| `lib/src/core/ai_tutor.dart` | Guardrail + jawaban lokal pengganti Flask RAG (allowlist topik, fallback, 200 kata) |
| `lib/src/data/` | Model, konten seed (8 modul, 4 simulator, 12 badge, 5 sesi), state Riverpod + persistensi Hive |
| `lib/src/router/app_router.dart` | Peta GoRouter 28 layar + route guard token |
| `lib/src/ui/widgets/clay_widgets.dart` | Tombol clay, chip, tag difficulty, bar segmen, field, dialog, dialog konfirmasi |
| `lib/src/ui/screens/` | Semua H-01…H-18a |
| `assets/mascot/` | 26 SVG maskot |

## Yang sudah jalan

- Splash (boot sequence + cek token), onboarding 3 slide, login, register, logout.
- Lima tab persisten: Home, Materi, Simulasi, AI Tutor, Profil.
- Materi: filter difficulty benar-benar menyaring, cari, detail read-only, progres baca ikut scroll, tandai selesai (+50 XP), prefill "Tanya AI".
- Simulasi: hub + filter, intro per tingkat, play **landscape + immersiveSticky**, hasil dengan XP dan defense insight. Phishing memilih email, Brute Force mengirim attempt sampai 429, SQL Injection membandingkan query, Auth Attack lima langkah.
- AI Tutor: daftar sesi, chat, sumber (bottom sheet), like/dislike, penghitung 200 kata yang mematikan tombol kirim, fallback out-of-scope, hapus satu sesi (tanpa batch).
- Profil, progress detail, koleksi badge (earned vs locked + dialog detail), settings (tema instan lewat Hive, notifikasi, hapus cache, logout), tentang app.
- Tema: White default, Dark "Clay Night" tersimpan dan berlaku instan.
- State tersimpan di Hive (XP, progres, badge, chat), token di `flutter_secure_storage`.

## Belum disambungkan

Backend Laravel/FCM tidak dipanggil; API async memakai data seed dengan bentuk yang sama
seperti endpoint PRD §10. Ganti `Seed`/`AppStateController` dengan implementasi Dio saat
`/api/mobile/*` tersedia.
