# Security Cat Mobile

Prototipe Flutter dari `PRD Security Cat - Mobile Edition (Android).md`, mengikuti
`ListKebutuhanHalaman.md` dan mock HTML awal (lokal, tidak ikut repo).

## Menjalankan

Backend harus hidup (`php artisan serve` di `C:\laragon\www\Security-Cat`, port 8000).

```
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/mobile/v1
```

- Emulator Android: `10.0.2.2` (default bila `--dart-define` tidak diisi).
- Device fisik (LAN): ganti host dengan IP LAN, mis. `http://192.168.1.10:8000/api/mobile/v1`.
- Produksi: `https://<domain>/api/mobile/v1`.

Base URL selalu berakhir di `/api/mobile/v1`; repository memakai path relatif
(`/auth/login`, `/me`). Login memakai akun backend Security Cat (email **atau** callsign).
Tidak ada lagi token demo.

Versi web juga sudah dibangun di `build/web`:

```
php -S 127.0.0.1:8111 -t build/web
```

Catatan: secure storage tidak tersedia di web, jadi sesi web hanya bertahan selama tab hidup.

## Struktur

| Path | Isi |
|---|---|
| `lib/main.dart` | Bootstrap: Hive, orientasi, tema, router |
| `lib/src/core/theme/clay.dart` | Token warna/radius/spacing/tipografi, background clay, dua tema |
| `lib/src/core/api/` | `ApiClient` Dio (Bearer, timeout, mapping 401/422/jaringan), `ApiConfig` (`API_BASE_URL`), `ApiException` |
| `lib/src/core/ai_tutor.dart` | Guardrail + jawaban lokal pengganti Flask RAG (allowlist topik, fallback, 200 kata) |
| `lib/src/data/` | Model konten seed, model auth JSON (`models/`), `repositories/`, `controllers/`, state Riverpod + persistensi Hive |
| `lib/src/router/app_router.dart` | Peta GoRouter 28 layar + route guard token |
| `lib/src/ui/widgets/clay_widgets.dart` | Tombol clay, chip, tag difficulty, bar segmen, field, dialog, dialog konfirmasi |
| `lib/src/ui/screens/` | Semua H-01…H-18a |
| `assets/mascot/` | 26 SVG maskot |

## Yang sudah jalan

- Login/register/logout memakai API backend (`/api/mobile/v1`), token Sanctum asli disimpan di
  `flutter_secure_storage`; 401 menghapus sesi dan kembali ke login dengan pesan.
- Splash memvalidasi token lewat `/me`; token valid langsung masuk home tanpa login ulang.
- Splash (boot sequence), onboarding 3 slide.
- Lima tab persisten: Home, Materi, Simulasi, AI Tutor, Profil.
- Materi: filter difficulty benar-benar menyaring, cari, detail read-only, progres baca ikut scroll, tandai selesai (+50 XP), prefill "Tanya AI".
- Simulasi: hub + filter, intro per tingkat, play **landscape + immersiveSticky**, hasil dengan XP dan defense insight. Phishing memilih email, Brute Force mengirim attempt sampai 429, SQL Injection membandingkan query, Auth Attack lima langkah.
- AI Tutor: daftar sesi, chat, sumber (bottom sheet), like/dislike, penghitung 200 kata yang mematikan tombol kirim, fallback out-of-scope, hapus satu sesi (tanpa batch).
- Profil, progress detail, koleksi badge (earned vs locked + dialog detail), settings (tema instan lewat Hive, notifikasi, hapus cache, logout), tentang app.
- Tema: White default, Dark "Clay Night" tersimpan dan berlaku instan.
- State tersimpan di Hive (XP, progres, badge, chat), token di `flutter_secure_storage`.

## Belum disambungkan

Materi, simulator, chat, dan badge masih memakai data seed lokal. Setelah login, identitas dan XP
dari `/me` disalin ke profil lokal supaya layar tidak menampilkan data seed; sumber XP tetap server.
Ganti `Seed`/`AppStateController` dengan repository API di PRD-04 s/d PRD-06.
