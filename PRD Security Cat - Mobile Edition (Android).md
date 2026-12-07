# 📄 PRODUCT REQUIREMENTS DOCUMENT (PRD)
## Security Cat — Mobile Edition (Android)

| Field | Value |
|---|---|
| **Product Name** | Security Cat Mobile |
| **Version** | 1.0 (Prototype) |
| **Platform** | Android (min. API 28 / Android 9) |
| **Framework** | Flutter 3.x + Dart 3.x |
| **Backend** | Laravel 13 + Sanctum (REST API layer) |
| **AI Service** | Flask (Python) — RAG + ChatBot API |
| **Database** | MySQL (app data) + Chroma/FAISS (vector) |
| **Design Style** | Clay-Retro Gaming — permukaan clay lembut, tipografi pixel, aksen neon |
| **Author** | Kelompok Tacet Discord |
| **Date** | 5 November 2026 |
| **Status** | Draft → Approved for Development |
| **Reference Doc** | SKPL Security Cat v2.5 (Revisi Integrasi Chat-AI) |
| **Target** | Prototype dalam 4 hari → Internal Testing |

---

## DAFTAR ISI

1. [Executive Summary](#1-executive-summary)
2. [Product Vision & Goals](#2-product-vision--goals)
3. [Scope — In & Out](#3-scope--in--out)
4. [Target Users & Personas](#4-target-users--personas)
5. [Platform & Technical Requirements](#5-platform--technical-requirements)
6. [Design System & Branding](#6-design-system--branding)
7. [Feature Specifications](#7-feature-specifications)
8. [User Flows](#8-user-flows)
9. [Screen Inventory & Navigation](#9-screen-inventory--navigation)
10. [API Requirements](#10-api-requirements)
11. [Data Model & Storage](#11-data-model--storage)
12. [Security Requirements](#12-security-requirements)
13. [AI Guardrails & Safety Policy](#13-ai-guardrails--safety-policy)
14. [Non-Functional Requirements](#14-non-functional-requirements)
15. [Offline & Cache Strategy](#15-offline--cache-strategy)
16. [Notification Strategy](#16-notification-strategy)
17. [Testing Plan](#17-testing-plan)
18. [Sprint Plan — 4 Hari Prototype](#18-sprint-plan--4-hari-prototype)
19. [Post-Prototype Roadmap](#19-post-prototype-roadmap)
20. [Risks & Mitigations](#20-risks--mitigations)
21. [Definition of Done](#21-definition-of-done)
22. [Acceptance Criteria](#22-acceptance-criteria)
23. [Glossary](#23-glossary)
24. [Appendix](#24-appendix)

---

## 1. EXECUTIVE SUMMARY

**Security Cat Mobile** adalah companion application Android dari platform web edukasi cybersecurity *CyberAttack Simulator Edu — Security Cat*. Aplikasi ini memfokuskan pengalaman belajar keamanan siber ke dalam format mobile yang portabel, ringan, dan engaging dengan visual style **clay-retro gaming**: permukaan lembut, tipografi pixel, dan aksen neon.

Versi mobile ini **bukan pengganti** sistem web, melainkan pelengkap yang menyediakan:

- Akses cepat ke 4 simulator serangan (Phishing, Brute Force, SQL Injection, Authentication Attack) dalam mode **fullscreen landscape**.
- Pembacaan materi dasar (FR-03) sebagai prasyarat sebelum simulasi.
- Chat-AI Tutor sebagai pendamping belajar berbasis RAG.
- Gamifikasi lengkap (XP, level, badge, progress).
- Autentikasi dan profil pengguna yang tersinkronisasi dengan backend Laravel.

**Cakupan:** 9 fitur fungsional dari SKPL (FR-01, 02, 03, 04, 05, 06, 07, 12, 14, 15, 17) + fitur pendukung (dashboard, settings, notifikasi, cache offline).

**Target:** Prototype fungsional dalam **4 hari kerja**, dilanjutkan internal testing.

---

## 2. PRODUCT VISION & GOALS

### 2.1 Vision Statement

> *"Belajar cybersecurity di genggaman tangan, dengan pengalaman visual retro-gaming yang imersif, aman, dan edukatif."*

### 2.2 Goals

| No | Goal | Metric Keberhasilan |
|---|---|---|
| G-1 | Memberikan akses belajar cybersecurity yang portabel | App terinstall & bisa digunakan di Android 9+ |
| G-2 | Menyediakan 4 simulator interaktif dalam format mobile | Semua simulator bisa dimainkan fullscreen landscape |
| G-3 | Menyediakan pendamping belajar AI yang aman | Chat-AI menjawab sesuai konteks, menolak topik berbahaya |
| G-4 | Menjaga kontinuitas progress dengan sistem web | XP, badge, level sinkron via API |
| G-5 | Memberikan pengalaman visual yang engaging | Konsisten dengan brand clay-retro, SUS ≥ 70 |
| G-6 | Prototype siap demo dalam 4 hari | Semua screen ada, navigasi jalan, core flow demo-able |

### 2.3 Prinsip Desain

1. **Edukasi dulu, serangan tidak.** Semua simulasi bersifat dummy dan terisolasi.
2. **Simpel di mobile.** Tidak semua fitur web perlu di-port. Fokus pada yang esensial.
3. **Immersive simulator.** Pengalaman simulasi harus fullscreen landscape, tanpa distraksi.
4. **AI sebagai tutor, bukan tool hacking.** Batasan ketat pada topik yang boleh dan tidak boleh dijawab.
5. **Style retro, usability modern.** Tipografi pixel dan permukaan clay, tapi layout dan interaksi tetap mobile-first dan accessible.

---

## 3. SCOPE — IN & OUT

### 3.1 In Scope (Fitur yang Dibangun)

| Kode SKPL | Fitur | Level Detail |
|---|---|---|
| FR-01 | Autentikasi Pengguna | Register, Login, Logout, Sanctum token, route guard |
| FR-02 | Profil & Progress | Lihat profil, XP, level, rank, badge, progress per modul |
| FR-03 | Modul Materi | Daftar modul (filter difficulty), baca materi read-only, tombol "Tanya AI" |
| FR-04 | Phishing Simulator | Simulasi sederhana, hasil akhir, fullscreen landscape |
| FR-05 | Brute Force Simulator | Simulasi sederhana, hasil akhir, fullscreen landscape |
| FR-06 | SQL Injection Simulator | Simulasi sederhana, hasil akhir, fullscreen landscape |
| FR-07 | Authentication Attack Simulator | Simulasi sederhana, hasil akhir, fullscreen landscape |
| FR-12 | Gamifikasi | XP bar, level indicator, badge collection (earned + locked), progress bar |
| FR-14 | Manajemen Level | Difficulty konten (Beginner/Intermediate/Advanced) + level pengguna |
| FR-15 | Asisten Belajar AI | Chat UI, loading indicator, fallback, feedback (like/dislike), word limit 200 |
| FR-17 | Integrasi AI & Riwayat Chat | Kirim ke backend → Flask → ChatBot API, simpan history, source refs |

### 3.2 In Scope (Fitur Pendukung)

| Fitur | Keterangan |
|---|---|
| Splash Screen | Logo Security Cat + fade-in lembut (bukan animasi pixel-step) |
| Onboarding | 2-3 slide pengantar, bisa skip |
| Home / Dashboard | Greeting, XP, level, quick actions, recent activity |
| Bottom Navigation | 5 tab: Home, Materi, Simulasi, AI Tutor, Profil |
| Settings | Logout, hapus cache, toggle notifikasi, tentang app |
| Push Notification | Badge baru + AI reply selesai (via FCM) |
| Offline Cache | Profil, progress, daftar simulator, materi/sumber (via Hive) |
| Source Viewer (ringkas) | Chip/expandable referensi materi pada jawaban AI |

### 3.3 Out of Scope (TIDAK dibangun di mobile)

| Kode SKPL | Fitur | Alasan |
|---|---|---|
| FR-08 | Defense Simulator | Tidak perlu di mobile, tetap simple |
| FR-09 | Security Log Penuh | Tidak perlu di mobile, cukup hasil akhir |
| FR-10 | Kuis & Penilaian | Tidak termasuk permintaan |
| FR-11 | Scenario Mode | Tidak termasuk permintaan |
| FR-13 | Dashboard Administrator | Tetap di web |
| FR-16 (admin) | Manajemen Knowledge Base | Tetap di web admin |
| — | Voice input chat | Tidak perlu |
| — | Biometric login | Tidak perlu |
| — | Screenshot protection | Tidak perlu |
| — | Level-up notification | Tidak ada di project |
| — | Study reminder notification | Tidak ada di project |
| — | Batch delete chat | Tidak diizinkan |
| — | Hapus pesan individual (yang sudah dijawab) | Tidak diizinkan |

---

## 4. TARGET USERS & PERSONAS

### 4.1 Primary User

| Atribut | Detail |
|---|---|
| **Nama Persona** | "Mahasiswa Security" |
| **Usia** | 18–25 tahun |
| **Background** | Mahasiswa D3/S1 Teknik Informatika / Sistem Informasi |
| **Device** | Android 9+, layar 5.5"–6.7" |
| **Koneksi** | Campuran WiFi & mobile data, kadang offline |
| **Goal** | Belajar cybersecurity dasar, mengerjakan simulasi, bertanya ke AI |
| **Pain Point** | Materi terlalu padat, tidak ada media visual interaktif di HP, bingung kalau ada pertanyaan di luar jam kuliah |
| **Tech Literacy** | Menengah–tinggi (familiar dengan app edukasi & game mobile) |

### 4.2 Secondary User

| Atribut | Detail |
|---|---|
| **Nama Persona** | "Dosen Pengantau" |
| **Role** | Memantau progress mahasiswa (via web, bukan mobile) |
| **Mobile Access** | Tidak diperlukan. Admin tetap di web. |

### 4.3 User Roles di Mobile

| Role | Akses |
|---|---|
| **Guest** (belum login) | Hanya bisa lihat splash, onboarding, login/register |
| **Pengguna / Mahasiswa** | Semua fitur mobile: materi, simulator, AI chat, gamifikasi, profil |
| **Admin** | ❌ Tidak ada akses admin di mobile |

---

## 5. PLATFORM & TECHNICAL REQUIREMENTS

### 5.1 Mobile Client

| Komponen | Spesifikasi |
|---|---|
| **Framework** | Flutter 3.x (stable channel) |
| **Bahasa** | Dart 3.x |
| **Min SDK** | Android API 28 (Android 9 Pie) |
| **Target SDK** | Android API 34 (Android 14) |
| **State Management** | Riverpod 2.x |
| **Navigation** | GoRouter (declarative, nested nav) |
| **HTTP Client** | Dio 5.x (interceptor: auth token, retry, logging) |
| **Local Storage (cache)** | Hive 2.x |
| **Secure Storage (token)** | flutter_secure_storage 9.x |
| **Push Notification** | firebase_messaging 15.x (FCM) |
| **SVG Rendering** | flutter_svg 2.x (logo Security Cat) |
| **Animation** | flutter_animate + implicit/explicit animations |
| **Font Loading** | google_fonts package (Press Start 2P, Silkscreen, Share Tech Mono, Inter, Roboto Mono) |
| **Orientation Control** | SystemChrome.setPreferredOrientations + immersiveSticky |
| **Build Output** | APK (debug & release), AAB (internal testing) |

### 5.2 Backend (Laravel — Tambahan untuk Mobile)

| Komponen | Spesifikasi |
|---|---|
| **Auth** | Laravel Sanctum (token-based, terpisah dari session guard web) |
| **API Prefix** | `/api/mobile/*` (dipisah dari Inertia routes) |
| **Middleware** | `auth:sanctum` + `throttle:30,1` (rate limit chat) |
| **Migration** | Tambah kolom `platform` ENUM('web','mobile') di `chat_sessions` |
| **Scheduled Job** | `chatCleanup` — hapus chat > 30 hari |
| **Events** | `BadgeEarned`, `AiReplyCompleted` → trigger FCM push |
| **Validation** | Maks 200 kata di `ChatAskRequest` (server-side) |

### 5.3 AI Service (Flask — Penyesuaian)

| Komponen | Spesifikasi |
|---|---|
| **Guardrail** | Topic allowlist + blocklist (regex + keyword matching) |
| **System Prompt** | Instruksi: konteks edukasi Security Cat saja |
| **Word Limit** | Validasi ≤ 200 kata (double-check di backend) |
| **Response Format** | JSON: `content`, `source_refs[]`, `fallback`, `safe_response` |
| **Fallback** | Pesan aman jika out-of-scope / API error / retrieval kosong |
| **API Key** | Hanya di environment variable Flask, TIDAK pernah dikirim ke client |

### 5.4 Infrastructure

| Komponen | Spesifikasi |
|---|---|
| **Server** | Ubuntu 22.04 LTS, Nginx |
| **Hosting** | Vercel / Railway (sesuai SKPL) |
| **DB** | MySQL |
| **Vector DB** | Chroma / FAISS (pada Flask AI Service) |
| **LLM** | ChatBot API (Google) — dipanggil dari Flask |
| **Push** | Firebase Cloud Messaging (FCM) |
| **CI/CD** | Manual untuk prototype; GitHub Actions untuk post-prototype |

---

## 6. DESIGN SYSTEM & BRANDING

### 6.1 Brand Identity

| Elemen | Detail |
|---|---|
| **Logo** | Security Cat: kucing tidur melingkar + globe, outline cyan/turquoise |
| **Tagline** | *"Explore Your Mind. Master Your Patterns. Level Up Your Life."* (adaptasi dari referensi) |
| **Mascot** | Security Cat versi SVG flat (cyan/navy) untuk logo, loading, empty state, dan dekorasi |
| **Tone of Voice** | Semi-formal edukatif + playful gaming ("Hero", "Quest", "Level Up") |

### 6.2 Color Palette

Dua mode tema: **White Mode (default)** dan **Dark Mode**. Aksen neon identik di kedua mode; hanya latar, permukaan, garis, dan warna teks yang bertukar. Nama token di bawah sama dengan yang dipakai di mock HTML (`tokens.css` + `clay-screen.css`) dan menjadi acuan implementasi Flutter.

| Token (CSS) | White Mode (default) | Dark Mode | Pemakaian |
|---|---|---|---|
| `--color-accent` (Cyber Cyan) | `#00E5FF` | `#00E5FF` | Tombol utama, ikon tab aktif, highlight, isi bar XP |
| `--color-accent-2` (Glitch Magenta) | `#FF00FF` | `#FF00FF` | Tombol pelengkap, tag Intermediate, border bubble AI |
| `--color-accent-3` (XP Lime) | `#CCFF00` | `#CCFF00` | XP, tombol aksi, tag Advanced, bar progres |
| `--color-paper` | `#F7F9FD` | `#070B14` | Dasar latar screen (di bawah tiga radial-gradient) |
| `--color-paper-2` | `#EEF2FA` | `#162030` | Gradient bawah / band |
| `--color-surface` | `#FFFFFF` | `#162030` | Kartu, panel, tab bar, dialog |
| `--clay-line` / `--color-rule` | `#DBE3F2` | `#233044` | Border 2–3 px dan garis pemisah |
| `--color-ink` | `#0B1220` | `#FFFFFF` | Heading dan body |
| `--color-muted` | `#5A6883` | `#8B98AB` | Label sekunder, helper, placeholder |
| `--clay-inset` | `#EEF2FA` | `#0F1828` | Isian, chip, sub-panel tenggelam |
| `--clay-signal` | `#00707F` | `#00E5FF` | Fokus, link, ikon tab aktif, aksen teks |
| Alert Red | `#FF3366` | `#FF3366` | Error, hapus, logout |

**Aturan warna:**
- Default install pertama = **White Mode**, tanpa prompt memilih.
- Toggle tema di **Settings (H-17a)**, tersimpan Hive (`theme_mode`), berlaku instan lewat provider theme (Riverpod), tanpa restart.
- Tidak ada border hitam pekat. White mode memakai navy `#0B1220` untuk teks dan `#DBE3F2` untuk garis; dark mode memakai `#233044`.
- Teks di atas isian aksen (Cyan/Magenta/Lime) selalu `#0B1220`, bukan putih.
- Di white mode, Cyan terang tidak dipakai sebagai teks paragraf; link dan aksen teks memakai `--clay-signal` `#00707F` agar kontras ≥ 4.5:1.
- Neon Purple tidak lagi dipakai di UI; dekorasi latar memakai tiga radial-gradient clay (lihat §6.4).

**Tag difficulty (FR-14):** Beginner = Cyan · Intermediate = Magenta · Advanced = Lime (border + tint 14–26% di atas surface).

### 6.3 Typography

| Token | Font | Size | Weight | Casing | Pemakaian |
|---|---|---|---|---|---|
| **T1 · Display / Hero** | Press Start 2P | 17–27 px, fluid `clamp(1.05rem, 5.4vw, 1.7rem)` | Regular | UPPER | Judul splash, hero, skor besar |
| **T2 · Heading** | Silkscreen | 20–24 px | Regular | UPPER | Judul halaman, judul kartu, section |
| **T3 · Button** | Share Tech Mono | 15 px | Regular | UPPER | Label tombol, termasuk prefix `>` dan suffix `>>>` |
| **T4 · Label / Caption** | Share Tech Mono | 9–11 px | Regular | UPPER | Chip, tab, timestamp, label isian, helper |
| **T5 · Body** | Inter | 13–16 px | Regular / Medium | Sentence | Paragraf materi, chat, deskripsi |
| **T6 · Body Mono** | Roboto Mono | 13–14 px | Regular | Asli | Blok kode SQL, log terminal simulator |
| **T7 · Number / Stat** | Press Start 2P | 11–24 px | Regular | Angka | Level, XP, badge count, skor |

> ⚠️ **Aturan Penting:** Wajah pixel hanya untuk T1, T2, dan T7. T3/T4 memakai Share Tech Mono, body memakai Inter, dan kode memakai Roboto Mono. **VT323 tidak dipakai.** Jangan pernah memakai T1/T2 untuk kalimat lebih dari 5 kata.

### 6.4 Visual Elements & Components

Bahasa visual: **clay retro** — permukaan lembut, sudut bulat, bayangan berlapis, dengan tipografi pixel dan aksen neon.

| Elemen | Implementasi |
|---|---|
| **Background screen** | Tiga `radial-gradient` lembut (`#DFE9FB`, `#E4EEFC`, `#EDF1FA`) di atas `--color-paper`, `background-attachment: fixed` |
| **Card / Panel** | `--color-surface`, border 3 px `--clay-line`, radius 28 px, shadow berlapis `0 18px 34px` + `0 6px 12px` + inset highlight 1.5 px |
| **Sub-panel / inset** | `--clay-inset`, border 2 px `--clay-line`, radius 20 px, inset shadow 3 px |
| **Skala radius** | Kartu 28 · inset 20 · tombol 15 · field 12 · dialog 22–24 · chip/tab pill 999 |
| **Radius bersarang** | `inner radius = outer radius − padding`. Contoh: kartu 28 dengan padding 16 → isian 12. Hasil ≤ 0 jadi 0; bentuk pill tetap 999 |
| **Button** | Fill aksen (Cyan/Magenta/Lime), border 2.5 px warna accent-deep, radius 15, key shadow `0 5px 0`, glow `0 10px 22px`; prefix `>` dan suffix `>>>` |
| **Button state** | Hover naik 1 px; tekan turun 3 px dengan key shadow 2 px; disabled memakai inset + teks muted; error Alert Red; sukses Lime |
| **Chip / Tag** | Pill, border 2 px, latar inset, teks Share Tech Mono 10 px; tag difficulty memakai border cyan/magenta/lime + tint |
| **Tab bar** | Surface, border-top 3 px, shadow ke atas, `backdrop-filter: blur(16px)` saat lengket; tab aktif = ikon dalam kotak cyan-tint + border signal |
| **XP / progress bar** | Segmen pill (radius 999), track `--clay-line`, isi Cyan; varian CTA berisi Lime |
| **Divider** | Garis putus-putus 2 px + karakter `◆ ✦ ★` |
| **Glitch text** | Glow cyan lembut `0 4px 26px rgba(0,229,255,0.28)` pada T1/T2, bukan offset chromatic |
| **Code block** | Latar `#0D1526`, header `#16213A`, radius 12, teks `#DBE5F5`, Roboto Mono |
| **Focus ring** | Outline 3 px `--clay-signal`, offset 3 px, radius 8 |
| **Icon Set** | Sprite pixel 24×24 (custom SVG) |
| **Loading Indicator** | Typing dots 6 px membulat + teks "Security Cat is thinking…" |
| **Empty State** | Maskot Security Cat (SVG) + teks "No data yet, Hero!" |

> **Pensiun:** pixel border radius 0, notched corner, dan scanline overlay tidak dipakai lagi. Scanline dimatikan eksplisit (`.clay.scanlines::after { display: none; }`).

### 6.5 Spacing & Layout Grid

| Token | Value | Usage |
|---|---|---|
| `space-2xs` | 4dp | Gap ikon–teks, padding chip |
| `space-xs` | 8dp | Gap antar elemen rapat, padding internal kecil |
| `space-sm` | 12dp | Padding field, gap antar item list |
| `space-md` | 16dp | Padding card, gutter layar, gap antar elemen |
| `space-lg` | 24dp | Margin section, padding halaman |
| `space-xl` | 32dp | Gap antar section besar |
| `space-2xl` | 48dp | Pemisah blok konten / hero |
| `tap-target` | 48dp × 48dp | Minimum ukuran tombol & element interaktif |
| `gutter` | 16dp horizontal | Padding kiri-kanan semua screen |

### 6.6 Layout Principle

> **Style = Clay Retro Gaming. Structure = Modern Mobile-First.**

- Bottom navigation 5 tab (bukan replicate layout referensi game).
- Card, panel, dan tombol memakai permukaan clay bulat; spacing dan grid tetap modern.
- Fullscreen landscape **HANYA** untuk simulator play mode.
- Chat, materi, profil tetap portrait & scrollable.
- One-hand reachable: tombol utama di 1/3 bawah layar.
- Safe area: hormati status bar & navigation bar Android.

### 6.7 Dark Mode

Aplikasi **default white mode** (latar terang, sesuai referensi visual Font-Style). **Dark mode "Clay Night"** tersedia sebagai pilihan pengguna melalui toggle di Settings, tersimpan di Hive.

| Token | White Mode (default) | Dark Mode "Clay Night" |
|---|---|---|
| `--color-paper` | `#F7F9FD` | `#070B14` |
| `--color-surface` | `#FFFFFF` | `#162030` |
| `--clay-line` / `--color-rule` | `#DBE3F2` | `#233044` |
| `--color-ink` | `#0B1220` | `#FFFFFF` |
| `--color-muted` | `#5A6883` | `#8B98AB` |
| `--clay-inset` | `#EEF2FA` | `#0F1828` |
| `--clay-signal` | `#00707F` | `#00E5FF` |

Aksen neon (Cyan/Magenta/Lime) serta Alert Red identik di kedua mode. Di dark mode bayangan kartu lebih dalam dan glow aksen lebih terlihat. Tidak ada scanline maupun notched corner di kedua mode.

---

## 7. FEATURE SPECIFICATIONS

### 7.1 FR-01: Autentikasi Pengguna

| Aspek | Detail |
|---|---|
| **Tujuan** | Mengidentifikasi pengguna dan melindungi akses fitur |
| **Metode** | Email + Password (login biasa, TANPA biometrik) |
| **Token** | Laravel Sanctum: `access_token` (15 min) + `refresh_token` (7 hari) |
| **Storage** | `flutter_secure_storage` (encrypted, bukan SharedPreferences) |
| **Register** | Nama, email, password (min 8 char), konfirmasi password |
| **Login** | Email + password → return token + user data |
| **Logout** | Revoke token di server + hapus local storage + redirect ke login |
| **Route Guard** | Semua screen kecuali splash/onboarding/login/register butuh token valid |
| **Token Expired** | Auto-refresh via interceptor. Jika refresh gagal → redirect login |
| **Session Timeout** | 7 hari (refresh token expiry). Setelah itu harus login ulang |
| **Error Handling** | Invalid credentials → pesan "Email atau password salah". Network error → retry |

**Acceptance Criteria:**
- [ ] User bisa register dengan data valid → akun tercipta di MySQL
- [ ] User bisa login → token tersimpan di secure storage → masuk home
- [ ] User bisa logout → token revoked → redirect ke login
- [ ] Token expired → auto refresh → tidak perlu login ulang (selama < 7 hari)
- [ ] Refresh token expired → redirect ke login dengan pesan "Sesi berakhir"
- [ ] Input invalid → validasi client-side + server-side, pesan error jelas
- [ ] API key / token TIDAK pernah tampil di logcat / network inspector client

---

### 7.2 FR-02: Profil & Progress

| Aspek | Detail |
|---|---|
| **Tujuan** | Menampilkan identitas, capaian, dan progres belajar pengguna |
| **Data Ditampilkan** | Nama, email, avatar (default: logo Security Cat), level, rank, total XP, XP bar ke level berikutnya |
| **Progress** | Persentase completion per modul & per simulator |
| **Badge** | Jumlah badge earned, preview 3 badge terbaru |
| **Aktivitas** | Riwayat singkat: simulator terakhir, chat terakhir, materi terakhir |
| **Edit Profil** | ❌ Tidak di mobile. Edit profil tetap di web. |
| **Sumber Data** | API: `GET /api/mobile/profile`, `GET /api/mobile/progress`, `GET /api/mobile/xp-summary` |
| **Cache** | Hive: profil & progress di-cache untuk offline view |

**Acceptance Criteria:**
- [ ] Profil menampilkan nama, email, level, rank, XP, XP bar
- [ ] Progress menampilkan % per modul dan per simulator
- [ ] Badge collection menampilkan semua badge (earned = berwarna, locked = grayscale + lock icon)
- [ ] Data sinkron dengan backend (jika user selesai simulator di web, mobile update saat refresh)
- [ ] Offline: tampilkan cached data + banner "Offline — data mungkin tidak terbaru"

---

### 7.3 FR-03: Modul Materi

| Aspek | Detail |
|---|---|
| **Tujuan** | Memberikan pengetahuan dasar SEBELUM user memulai simulasi |
| **Tampilan** | Daftar modul (list/card) + Detail materi (read-only, scrollable) |
| **Filter** | Difficulty tag: Beginner / Intermediate / Advanced |
| **Konten** | Judul, deskripsi, isi materi (teks + gambar), estimasi waktu baca |
| **Aksi** | Baca, tandai selesai (trigger progress update), tombol "Tanya AI tentang materi ini" |
| **Batasan** | User hanya bisa **melihat dokumentasi**, tidak bisa edit, tidak bisa download |
| **Sumber Data** | API: `GET /api/mobile/modules?difficulty=X`, `GET /api/mobile/modules/{id}` |
| **Cache** | Hive: daftar modul + konten materi terakhir dibaca |
| **Knowledge Base** | ❌ Manajemen KB tetap di web admin. Mobile hanya consume. |

**Pre-fill Chat AI:**
Saat user tekan "Tanya AI tentang materi ini":
1. Buat sesi chat baru (atau reuse sesi aktif).
2. Prefill input dengan: `"Jelaskan tentang [judul materi] dengan bahasa yang lebih sederhana."`
3. User bisa edit prefill sebelum kirim.
4. Redirect ke Chat Room.

**Acceptance Criteria:**
- [ ] Daftar modul tampil dengan filter difficulty
- [ ] Detail materi bisa dibaca (scroll, teks + gambar)
- [ ] Tombol "Tanya AI" berfungsi dan prefills chat
- [ ] Menandai materi selesai memperbarui progress di backend
- [ ] Offline: materi terakhir yang dibuka masih bisa dibaca dari cache
- [ ] Tidak ada fitur edit/delete/download materi di mobile

---

### 7.4 FR-04: Phishing Simulator

| Aspek | Detail |
|---|---|
| **Tujuan** | Melatih user mengenali email phishing vs legitimate |
| **Mode Tampil** | **Fullscreen Landscape** + Immersive (hide status bar & nav bar) |
| **Kompleksitas** | Sederhana — fokus pada hasil akhir, bukan animasi kompleks |
| **Mekanisme** | Tampilkan 2-3 email (1 phishing, 1 asli). User pilih mana yang phishing. |
| **Langkah** | 1) Intro (portrait) → 2) Baca email → 3) Pilih → 4) Hasil (portrait) |
| **Hasil** | Benar: "Email terdeteksi sebagai phishing! +XP". Salah: "Email sebenarnya legitimate. Coba lagi? +XP kecil" |
| **Defense Insight** | Tampilkan 1-2 kalimat: "Indikator phishing: sender mismatch, urgency, link shortener" |
| **Difficulty** | Beginner: 1 obvious phishing. Intermediate: 2 subtle. Advanced: 3 dengan social engineering |
| **Data** | Semua email & link adalah **dummy/fiktif**. Tidak ada URL nyata. |
| **API** | `POST /api/mobile/simulations/4/start` → `POST /api/mobile/simulations/4/finish` |

**Acceptance Criteria:**
- [ ] Simulator terbuka dalam fullscreen landscape saat ditekan "Mulai"
- [ ] Status bar & navigation bar Android tersembunyi (immersiveSticky)
- [ ] User bisa memilih email yang dicurigai phishing
- [ ] Hasil ditampilkan setelah pilihan (benar/salah + penjelasan singkat)
- [ ] XP diberikan sesuai aturan backend
- [ ] Kembali ke portrait setelah hasil
- [ ] Tidak ada link/URL nyata yang bisa diklik
- [ ] Data simulasi tersimpan di backend

---

### 7.5 FR-05: Brute Force Simulator

| Aspek | Detail |
|---|---|
| **Tujuan** | Mendemonstrasikan serangan brute force & efektivitas rate limiting |
| **Mode Tampil** | **Fullscreen Landscape** + Immersive |
| **Mekanisme** | Animasi/text sequence: percobaan login berulang (attempt 1, 2, 3...). Pada attempt N, rate limiting aktif → blokir. |
| **Langkah** | 1) Intro → 2) Lihat attempt berjalan → 3) Rate limit trigger → 4) Hasil |
| **Hasil** | "Rate limiting berhasil memblokir setelah X attempt. +XP" |
| **Defense Insight** | "Rate limiting membatasi percobaan login dari satu sumber dalam waktu tertentu." |
| **Difficulty** | Beginner: 5 attempts lalu block. Intermediate: 10. Advanced: adaptive (semakin lama semakin lambat) |
| **Interaktivitas** | User bisa tekan "Lihat Detail Attempt" untuk expand log sederhana |
| **API** | `POST /api/mobile/simulations/5/start` → `POST /api/mobile/simulations/5/finish` |

**Acceptance Criteria:**
- [ ] Fullscreen landscape, immersive mode
- [ ] Animasi/sequence attempt login terlihat
- [ ] Rate limiting ter-trigger pada threshold yang sesuai difficulty
- [ ] Hasil + XP ditampilkan
- [ ] Kembali portrait setelah selesai
- [ ] Tidak ada kredensial nyata yang dipakai

---

### 7.6 FR-06: SQL Injection Simulator

| Aspek | Detail |
|---|---|
| **Tujuan** | Menunjukkan perbedaan query vulnerable vs parameterized (protected) |
| **Mode Tampil** | **Fullscreen Landscape** + Immersive |
| **Mekanisme** | Tampilkan form input dummy. User ketik payload SQL (atau pilih dari preset). Sistem tampilkan 2 kolom: Query Vulnerable (terpengaruh) vs Query Protected (parameterized, aman). |
| **Langkah** | 1) Intro → 2) Input/pilih payload → 3) Lihat perbandingan query → 4) Hasil |
| **Hasil** | "Input divalidasi. Query protected menggunakan parameterized statement. +XP" |
| **Defense Insight** | "Parameterized query / prepared statement mencegah manipulasi query melalui input." |
| **Difficulty** | Beginner: preset payload `' OR 1=1 --`. Intermediate: user ketik sendiri. Advanced: multi-layer |
| **Keamanan** | Query yang ditampilkan adalah **TEKS STATIS/DUMMY**. Tidak ada eksekusi SQL nyata. Tidak ada database nyata. |
| **API** | `POST /api/mobile/simulations/6/start` → `POST /api/mobile/simulations/6/finish` |

**Acceptance Criteria:**
- [ ] Fullscreen landscape, immersive mode
- [ ] Form input dummy tersedia (atau preset payload)
- [ ] Perbandingan vulnerable vs protected query ditampilkan jelas
- [ ] Tidak ada eksekusi SQL nyata (hanya visualisasi teks)
- [ ] Hasil + XP ditampilkan
- [ ] Kembali portrait setelah selesai

---

### 7.7 FR-07: Authentication Attack Simulator

| Aspek | Detail |
|---|---|
| **Tujuan** | Mendemonstrasikan serangan terhadap alur autentikasi & pertahanan (MFA, session management) |
| **Mode Tampil** | **Fullscreen Landscape** + Immersive |
| **Mekanisme** | Alur login sederhana → attacker coba bypass → MFA block → session hijacking attempt → defense (token rotation, httpOnly cookie concept) |
| **Langkah** | 1) Intro → 2) Lihat alur attack → 3) Defense ter-trigger → 4) Hasil |
| **Hasil** | "MFA berhasil memblokir unauthorized access. +XP" |
| **Defense Insight** | "Multi-Factor Authentication menambahkan lapisan verifikasi kedua. Session token harus di-rotate setelah login." |
| **Difficulty** | Beginner: password-only attack → MFA block. Intermediate: + session fixation. Advanced: + token theft |
| **API** | `POST /api/mobile/simulations/7/start` → `POST /api/mobile/simulations/7/finish` |

**Acceptance Criteria:**
- [ ] Fullscreen landscape, immersive mode
- [ ] Alur attack → defense terlihat step by step
- [ ] MFA / defense mechanism ter-visualisasi
- [ ] Hasil + XP ditampilkan
- [ ] Kembali portrait setelah selesai
- [ ] Semua data dummy, tidak ada sistem nyata

---

### 7.8 FR-12: Gamifikasi

| Aspek | Detail |
|---|---|
| **Tujuan** | Memotivasi belajar melalui sistem reward |
| **Komponen** | XP bar, Level indicator, Rank title, Badge collection, Progress bar per modul/simulator |
| **XP Sources** | Selesai materi, selesai simulator, gunakan AI chat (opsional, sesuai backend rule) |
| **Level System** | Berdasarkan total XP. Rank title: Novice → Apprentice → Adept → Expert → Master (contoh, sesuai backend) |
| **Badge Triggers** | First login, first simulator complete, all simulators complete, first AI chat, streak (jika ada), dsb. |
| **Tampilan** | XP bar: segmen pill. Badge: grid 3 kolom, earned = berwarna + glow, locked = grayscale + lock icon |
| **Notifikasi** | Badge baru → push notification (FCM). Level up → ❌ TIDAK perlu notification (keputusan user) |
| **Data** | Aturan XP/badge/level **sudah ada di backend**. Mobile hanya consume & display. |
| **API** | `GET /api/mobile/badges`, `GET /api/mobile/xp-summary`, `GET /api/mobile/gamification/summary` |

**Acceptance Criteria:**
- [ ] XP bar tampil di home & profil, style segmen pill
- [ ] Level + rank title terlihat
- [ ] Badge collection: semua badge tampil (earned + locked)
- [ ] Progress bar per modul/simulator terlihat
- [ ] Badge baru → push notification terkirim
- [ ] Level up → TIDAK ada push notification
- [ ] Data konsisten dengan backend (sinkron web-mobile)

---

### 7.9 FR-14: Manajemen Level

| Aspek | Detail |
|---|---|
| **Tujuan** | Mengorganisir konten berdasarkan tingkat kesulitan & menampilkan progresi pengguna |
| **Interpretasi** | **Keduanya**: (A) Difficulty konten + (B) Level pengguna |
| **(A) Difficulty Konten** | Setiap modul & simulator diberi tag: `Beginner` / `Intermediate` / `Advanced` |
| **(B) Level Pengguna** | Level 1, 2, 3, ... berdasarkan akumulasi XP (rule dari backend) |
| **Filter di Mobile** | Daftar materi & simulator bisa difilter berdasarkan difficulty |
| **Tampilan** | Tag colored: Beginner = Cyan, Intermediate = Magenta, Advanced = Lime |
| **Unlock Logic** | ❌ Tidak ada system unlock bertingkat di mobile. Semua konten bisa diakses, tapi ditandai difficulty. |
| **API** | `GET /api/mobile/levels`, filter param `?difficulty=beginner` di endpoints materi & simulator |

**Acceptance Criteria:**
- [ ] Setiap modul & simulator menampilkan tag difficulty
- [ ] Filter difficulty berfungsi di daftar materi & simulator
- [ ] Level pengguna (angka + rank) terlihat di profil & home
- [ ] XP bar menunjukkan progress ke level berikutnya
- [ ] Warna tag konsisten dengan design system

---

### 7.10 FR-15: Asisten Belajar AI (Chat-AI Tutor)

| Aspek | Detail |
|---|---|
| **Tujuan** | Pendamping belajar interaktif berbasis RAG + LLM |
| **UI** | Chat interface: message bubbles, input bar, send button, loading indicator |
| **Input** | Teks saja. **Maks 200 kata** per pesan. Word counter real-time di input bar. |
| **Loading** | Typing dots membulat + teks "Security Cat is thinking…" |
| **Response** | Jawaban AI + source refs (chip expandable) + feedback buttons |
| **Feedback** | Like 👍 / Dislike 👎 per jawaban assistant |
| **Fallback** | Jika AI error / out-of-scope / unsafe → tampilkan pesan aman (lihat §13) |
| **New Chat** | Tombol "+ New Chat" → buat sesi baru |
| **Session Limit** | Per akun (bukan per platform). Mobile & web share limit yang sama. |
| **Platform Tag** | Setiap sesi chat ditandai `platform: 'mobile'` di backend |
| **API** | `POST /api/mobile/chat/ask`, `GET /api/mobile/chat/sessions`, dll. |

**Acceptance Criteria:**
- [ ] User bisa ketik pertanyaan (maks 200 kata, counter terlihat)
- [ ] Kirim → loading indicator → jawaban muncul
- [ ] Jawaban menampilkan source refs (jika retrieval berhasil)
- [ ] Like/dislike button ada di setiap jawaban assistant
- [ ] Fallback message muncul jika AI error atau out-of-scope
- [ ] Word limit ditegakkan: tombol kirim disabled jika > 200 kata
- [ ] Tidak ada fitur voice input, image upload, atau file attachment
- [ ] Chat hanya teks

---

### 7.11 FR-17: Integrasi Layanan AI & Riwayat Chat

| Aspek | Detail |
|---|---|
| **Tujuan** | Menghubungkan chat UI dengan backend AI pipeline & menyimpan riwayat |
| **Pipeline** | Mobile → Laravel API → Flask AI Service → RAG Retrieval → Context Builder → ChatBot API → Response → Laravel simpan → Mobile tampilkan |
| **Chat History** | Disimpan di MySQL (`chat_sessions` + `chat_messages`) |
| **Separation** | Session mobile ≠ session web (kolom `platform`). Tapi limit total per akun. |
| **Retensi** | **30 hari**. Setelah 30 hari → auto-delete oleh scheduled job backend. |
| **Delete** | User bisa hapus **1 sesi per 1 sesi**. ❌ Tidak bisa batch delete. ❌ Tidak bisa hapus pesan individual yang sudah dijawab. |
| **Privacy** | User hanya bisa akses chat session miliknya (authorization per session) |
| **API Key** | ChatBot API key HANYA di Flask backend. Tidak pernah dikirim ke Laravel response, apalagi ke mobile. |
| **Source Refs** | Setiap jawaban assistant menyimpan `source_refs` (JSON): document title, chunk excerpt, module_id |
| **Sync** | Chat di mobile TIDAK muncul di web dan sebaliknya (platform separation). Tapi progress/XP tetap sinkron. |

**Acceptance Criteria:**
- [ ] Chat history tersimpan di backend dan bisa dibuka kembali
- [ ] Daftar sesi chat tampil (title, last message, timestamp)
- [ ] Buka sesi lama → semua pesan tampil (user + assistant)
- [ ] Hapus sesi: konfirmasi dialog → delete 1 sesi → hilang dari list
- [ ] Tidak ada tombol "Delete All" atau batch select
- [ ] Tidak bisa hapus pesan individual (hanya whole session)
- [ ] Retensi 30 hari: chat > 30 hari tidak muncul (backend cleanup)
- [ ] Session mobile tidak tercampur dengan session web
- [ ] API key tidak terlihat di network traffic client
- [ ] Source refs tampil sebagai chip/expandable di bawah jawaban AI

---

## 8. USER FLOWS

### 8.1 Flow: First-Time User (Onboarding → Home)
