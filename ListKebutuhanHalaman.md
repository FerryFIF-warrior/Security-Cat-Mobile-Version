# LIST KEBUTUHAN HALAMAN — Security Cat Mobile (Android)

> **Sumber:** `PRD Security Cat - Mobile Edition (Android).md` (seksi 1–7) + referensi visual `Font-Style.jpg`
> **Platform:** Flutter 3.x · GoRouter · Riverpod · **Default White Mode** (sesuai gambar referensi), **Dark Mode sebagai pilihan user** di Settings (pref disimpan Hive)
> **Tanggal:** 5 November 2026 · Status: Planning → Ready for Development

---

## 1. RINGKASAN SUMBER

### 1.1 Dari PRD
- **In scope:** FR-01, 02, 03, 04, 05, 06, 07, 12, 14, 15, 17 + fitur pendukung (splash, onboarding, dashboard, settings, notifikasi, cache offline).
- **Out of scope:** defense simulator, kuis, scenario, admin, voice input, biometrik, edit profil, hapus chat batch/individual, download materi.
- **Struktur navigasi:** Bottom Navigation **5 tab** — Home, Materi, Simulasi, AI Tutor, Profil.
- **Orientasi:** Portrait untuk semua halaman; **fullscreen landscape HANYA** saat simulator play mode.

### 1.2 Dari gambar referensi (`Font-Style.jpg`)
Poster bergaya RPG pixel ("PLAYER ONE") dipakai sebagai acuan **tipografi dan aksen warna**, bukan struktur visual:
- **Judul display** pixel blocky raksasa (arcade 8-bit) → dipetakan ke **Press Start 2P**.
- **Label/panel terminal** monospace uppercase (`WELCOME, HERO.`, `PLAYER STATUS`) → **Share Tech Mono**.
- **Tombol aksi** uppercase dengan prefix `>` dan suffix `>>>` (`> NEW GAME >>>`) → **Share Tech Mono** (mengikuti §6.3 PRD).
- **Caption kecil** uppercase monospace di bawah tombol (`START A NEW ADVENTURE`, `SAVE OFTEN.`) → **Share Tech Mono 9–11 px**.
- **Ornamen poster** (sudut siku HUD, scanline, glitch/chromatic offset) **tidak dipakai**. Penggantinya: permukaan clay bulat, border lembut, dan bayangan berlapis.
- ✅ **Catatan:** gambar referensi berlatar terang → acuan **white mode default** (latar terang + teks navy + aksen neon). **Dark mode** tersedia sebagai pilihan user di Settings; aksen neon (Cyan/Magenta/Lime) identik di kedua mode, hanya background/surface/garis/warna teks yang bertukar.

---

## 2. DESIGN SYSTEM GLOBAL

### 2.1 Warna — Dua Mode Tema (White Mode = default)
Aksen neon **identik di kedua mode**; hanya background, surface, garis, dan warna teks yang bertukar. Nama token di bawah sama dengan yang dipakai di mock HTML (`tokens.css` + `clay-screen.css`) dan menjadi acuan implementasi Flutter (PRD §6.2).

| Token (CSS) | White Mode (default) | Dark Mode "Clay Night" | Pemakaian |
|---|---|---|---|
| `--color-accent` (Cyber Cyan) | `#00E5FF` | `#00E5FF` | Tombol utama, ikon tab aktif, highlight |
| `--color-accent-2` (Glitch Magenta) | `#FF00FF` | `#FF00FF` | Tombol pelengkap, tag Intermediate, border bubble AI |
| `--color-accent-3` (XP Lime) | `#CCFF00` | `#CCFF00` | XP, tombol aksi, tag Advanced |
| `--color-paper` | `#F7F9FD` | `#070B14` | Dasar latar screen |
| `--color-paper-2` | `#EEF2FA` | `#162030` | Gradient bawah / band |
| `--color-surface` | `#FFFFFF` | `#162030` | Card, panel, tab bar, dialog |
| `--clay-line` / `--color-rule` | `#DBE3F2` | `#233044` | Border 2–3 px, garis pemisah |
| `--color-ink` | `#0B1220` | `#FFFFFF` | Heading, body |
| `--color-muted` | `#5A6883` | `#8B98AB` | Hint, placeholder, caption |
| `--clay-inset` | `#EEF2FA` | `#0F1828` | Isian, chip, sub-panel tenggelam |
| `--clay-signal` | `#00707F` | `#00E5FF` | Fokus, link, ikon tab aktif |
| Alert Red | `#FF3366` | `#FF3366` | Error, aksi destruktif |

**Aturan tema:**
- Default saat install pertama = **White Mode** (tanpa prompt memilih).
- Toggle tema ada di **Settings (H-17a)** → tersimpan Hive (`theme_mode`), berlaku instan via provider theme (Riverpod), tanpa restart app.
- Tidak ada border hitam pekat: white mode memakai navy `#0B1220` untuk teks dan `#DBE3F2` untuk garis.
- Teks di atas fill aksen (Cyan/Magenta/Lime) selalu `#0B1220`, bukan putih.
- Di white mode, Cyan terang tidak dipakai untuk teks paragraf; link dan aksen teks memakai `--clay-signal` `#00707F` agar kontras ≥ 4.5:1.
- Neon Purple dan scanline overlay tidak dipakai lagi.

**Tag difficulty (FR-14):** Beginner = Cyan · Intermediate = Magenta · Advanced = Lime (border + tint 14–26% di atas surface).

### 2.2 Tipografi — Token Font (PRD §6.3 + referensi gambar)
> Pakai `google_fonts`. **Aturan keras:** font pixel HANYA untuk heading/label/angka; body panjang WAJIB Inter, kode WAJIB Roboto Mono. **VT323 tidak dipakai.**

| Token | Font | Size | Weight | Casing | Pemakaian |
|---|---|---|---|---|---|
| **T1 · Display** | Press Start 2P | 17–27 px, `clamp(1.05rem, 5.4vw, 1.7rem)` | Regular | UPPER | Judul splash, hero, skor besar |
| **T2 · Heading** | Silkscreen | 20–24 px | Regular | UPPER | Judul halaman, judul kartu, section |
| **T3 · Button** | Share Tech Mono | 15 px | Regular | UPPER | Label tombol, prefix `>` dan suffix `>>>` |
| **T4 · Label / Caption** | Share Tech Mono | 9–11 px | Regular | UPPER | Chip, tab, timestamp, label isian, helper |
| **T5 · Body** | Inter | 13–16 px | Regular/Medium | Sentence | Paragraf materi, chat, deskripsi |
| **T6 · Body Mono** | Roboto Mono | 13–14 px | Regular | Asli | Code snippet SQL, terminal log simulator |
| **T7 · Number / Stat** | Press Start 2P | 11–24 px | Regular | Angka | `LEVEL 01`, XP, badge count |

**Aturan turunan:**
- Semua tombol utama: teks **T3 uppercase**, prefix `>` , suffix `>>>`, radius 15, tap-target ≥ 48dp.
- Di tabel halaman, **T3** juga dipakai untuk judul kartu kecil dan heading di dalam artikel; ukuran 15–18 px.
- Glitch text: glow cyan lembut (`0 4px 26px rgba(0,229,255,0.28)`) pada T1/T2 — bukan offset chromatic.
- Jangan pernah pakai T1/T2 untuk kalimat > 5 kata.

### 2.3 Spacing (PRD §6.5)
`space-2xs` 4 · `space-xs` 8 · `space-sm` 12 · `space-md` 16 · `space-lg` 24 · `space-xl` 32 · `space-2xl` 48 dp · tap-target `48×48` · gutter horizontal `16 dp`.

### 2.4 Komponen visual wajib (PRD §6.4)
Background tiga radial-gradient clay; card surface radius 28 dengan bayangan berlapis; sub-panel inset radius 20; button clay 3 varian (Cyan/Magenta/Lime) dengan key shadow `0 5px 0`; chip pill; separator garis putus-putus + `◆ ✦ ★`; XP bar segmen pill; loading typing dots; empty state mascot Security Cat. **Radius bersarang:** `inner = outer − padding` (kartu 28 + padding 16 → isian 12); hasil ≤ 0 jadi 0, pill tetap 999. **Pensiun:** pixel border radius 0, notched corner, scanline overlay.

---

## 3. PETA NAVIGASI (GoRouter)

```
/splash                     → H-01
/onboarding                 → H-02
/login                      → H-03
/register                   → H-04
/home                       → H-07  [tab 1]
/materi                     → H-08  [tab 2]
/materi/:id                 → H-09
/simulasi                   → H-10  [tab 3]
/simulasi/phishing/intro    → H-11
/simulasi/phishing/play     → H-12  (landscape fullscreen)
/simulasi/phishing/result   → H-13
/simulasi/bruteforce/...    → H-14, H-15, H-16
/simulasi/sqli/...          → H-17, H-18, H-19
/simulasi/authattack/...    → H-20, H-21, H-22
/ai                         → H-23  [tab 4]
/ai/session/:id             → H-24
/profil                     → H-26  [tab 5]
/profil/badges              → H-28
/profil/progress            → H-27  (bisa inline tab di H-26)
/settings                   → H-29
/settings/about             → H-30
```

**Route guard:** semua rute kecuali splash, onboarding, login, register butuh token valid (FR-01). Token expired → auto-refresh; refresh gagal → `/login` + pesan "Sesi berakhir".

**Bottom Nav (persisten di 5 tab saja):** Home · Materi · Simulasi · AI Tutor · Profil. Tidak muncul di splash/onboarding/auth/simulator play.

---

## 4. DAFTAR HALAMAN — DETAIL

> Kode: **H-xx** = halaman/screen · **D-xx** = dialog/overlay · **S-xx** = state global.
> Kolom "Font" merujuk token §2.2.

---

### BAGIAN A — ENTRY & AUTH (Guest)

#### H-01 · Splash Screen
| Aspek | Detail |
|---|---|
| Route | `/splash` |
| Orientasi | Portrait |
| Tujuan | Branding + bootstrap session check |
| Konten | Logo Security Cat (SVG, `flutter_svg`) + judul app **T1** glitch, tagline **T4** "Explore Your Mind. Master Your Patterns. Level Up Your Life.", fade-in lembut, typing dots **T4** saat cek token |
| Alur | Cek token → valid: ke `/home` · belum login: ke `/onboarding` · expired: refresh dulu |
| State | Loading (wajib), Error network → retry otomatis |

#### H-02 · Onboarding
| Aspek | Detail |
|---|---|
| Route | `/onboarding` |
| Orientasi | Portrait |
| Tujuan | Pengantar 2–3 slide, bisa skip |
| Konten | 3 slide: (1) Belajar cybersecurity, (2) 4 Simulator interaktif, (3) AI Tutor + gamifikasi. Ilustrasi pixel per slide, indicator dot/segment, tombol **T3** `> NEXT >>>`, link **T4** `SKIP`, slide terakhir tombol `> START >>>` → `/login` |
| Komponen | PageView swipe, tombol CTA di 1/3 bawah layar |
| State | Tampil hanya sekali per install (flag Hive) |

#### H-03 · Login
| Aspek | Detail |
|---|---|
| Route | `/login` |
| Orientasi | Portrait |
| Tujuan | Autentikasi email + password (FR-01) |
| Konten | Judul **T1/T2** "LOGIN", sublabel **T4** "PLAYER LOGIN", field Email + Password (label **T4**, input **T5**, placeholder Muted), checkbox show/hide password, tombol primary **T3** `> LOGIN >>>`, link **T4** "Belum punya akun? REGISTER", footer versi app |
| Aksi | Submit → `POST /api/mobile/*` → simpan token di `flutter_secure_storage` → `/home` |
| State | Idle · loading (tombol disabled + dots) · error kredensial ("Email atau password salah") · error network (retry) · validasi client-side (email format, password min 8) · banner "Sesi berakhir" jika redirect dari guard |
| API | Login endpoint Sanctum |

#### H-04 · Register
| Aspek | Detail |
|---|---|
| Route | `/register` |
| Orientasi | Portrait |
| Tujuan | Buat akun baru |
| Konten | Field: Nama, Email, Password (min 8), Konfirmasi Password — semua dengan helper/error text **T4** Alert Red, tombol **T3** `> CREATE CHARACTER >>>` (gaya RPG, sesuai tone "hero"), link kembali **T4** "SUDAH PUNYA AKUN? LOGIN" |
| Aksi | Validasi match password + strength → submit → auto-login → `/home` |
| State | Idle · loading · error server (email duplikat, validasi) · field error inline |

---

### BAGIAN B — SHELL & HOME

#### H-05 · Main Shell + Bottom Navigation
| Aspek | Detail |
|---|---|
| Route | parent `/home`, `/materi`, `/simulasi`, `ai`, `/profil` |
| Orientasi | Portrait |
| Tujuan | Kerangka tab utama (5 tab) |
| Konten | Bottom bar 5 item: ikon pixel 24×24 + label **T4** uppercase; active = Cyan + glow, inactive = Muted; bg Surface border atas 3px `--clay-line` + shadow ke atas; badge dot merah jika ada notifikasi AI/badge baru |
| Catatan | Persistensi tab state (IndexedStack) · tidak tampil di halaman auth & simulator play · safe-area Android dihormati |

#### H-06 · Home / Dashboard
| Aspek | Detail |
|---|---|
| Route | `/home` |
| Orientasi | Portrait · scrollable |
| Tujuan | Ringkasan harian pengguna (fitur pendukung PRD §3.2) |
| **Konten per blok:** | |
| 1. Header greeting | "WELCOME, HERO." chip **T4** (mirip chip di gambar) + nama user **T2** + jam/hari |
| 2. Player Status card | Panel HUD (gaya `PLAYER STATUS` di gambar): Level **T7**, rank title **T4** (Novice…Master), XP bar segmen pill + `current/next` **T7** |
| 3. HP-style stat bar | 3–4 bar progress (XP, Materi selesai, Simulator selesai, Chat) — LinearProgressIndicator custom segmen, label **T4** + nilai **T7** |
| 4. Quick actions | 3 tombol besar **T3** `> MULAI SIMULASI >>>` / `> BACA MATERI >>>` / `> TANYA AI >>>` — Cyan, Magenta, Lime |
| 5. Recent activity | List 3 item terakhir (simulator/materi/chat) — judul **T5**, timestamp **T4**, ikon pixel |
| 6. Badge preview | 3 badge terbaru (earned) → tap ke H-28 |
| **Aksi** | Quick action → tab terkait; activity → halaman terkait |
| **State** | Loading skeleton · Empty "No data yet, Hero!" + mascot · Offline banner **D-03** + data cache Hive · Error retry |
| **API** | `GET /profile`, `GET /xp-summary`, `GET /gamification/summary`, recent activity |

---

### BAGIAN C — MATERI (FR-03)

#### H-07 · Daftar Modul Materi
| Aspek | Detail |
|---|---|
| Route | `/materi` [tab 2] |
| Orientasi | Portrait · scrollable |
| Tujuan | Daftar modul + filter difficulty (FR-14) |
| Konten | Judul halaman **T2** "MATERI" · chip filter **T4**: `ALL / BEGINNER / INTERMEDIATE / ADVANCED` (warna Cyan/Magenta/Lime) · search field opsional · list card: judul **T3**, deskripsi 1 baris **T5**, tag difficulty **T4**, estimasi baca **T4**, progress checkmark jika selesai |
| Aksi | Tap card → H-08 · filter → refresh list `?difficulty=X` |
| State | Loading · empty per filter ("No modules here, Hero!") · error · offline (cache Hive: daftar + konten terakhir dibaca) |
| API | `GET /api/mobile/modules?difficulty=X` |

#### H-08 · Detail Modul (read-only)
| Aspek | Detail |
|---|---|
| Route | `/materi/:id` |
| Orientasi | Portrait · scrollable |
| Tujuan | Baca materi (tidak bisa edit/download) |
| Konten | Back button · tag difficulty **T4** + est. baca · judul **T2** · body materi **T5** (heading dalam **T3**, kode **T6**) · gambar konten · separator `◆ ✦ ★` · progress bar "sudah dibaca" · sticky action bar bawah: tombol **T3** `> SELESAI >>>` (tandai selesai) + `> TANYA AI >>>` (Magenta) |
| Aksi "Tanya AI" | Buat/reuse sesi chat → prefill input: `"Jelaskan tentang [judul] dengan bahasa yang lebih sederhana."` → user bisa edit → redirect ke H-24 |
| State | Loading konten · content cached Hive (bisa dibaca offline) · error/404 · tombol selesai: idle → loading → done (XP masuk) |
| API | `GET /modules/{id}` · `POST` tandai selesai → progress update |

---

### BAGIAN D — SIMULASI (FR-04…07) — 4 simulator × 3 sub-halaman

#### H-09 · Hub Daftar Simulator
| Aspek | Detail |
|---|---|
| Route | `/simulasi` [tab 3] |
| Orientasi | Portrait |
| Tujuan | Pilih salah satu dari 4 simulator + filter difficulty |
| Konten | Judul **T2** "SIMULASI" · chip filter difficulty **T4** (sama dgn H-07) · 4 card besar: ikon pixel, judul **T3** (`PHISHING`, `BRUTE FORCE`, `SQL INJECTION`, `AUTH ATTACK`), deskripsi **T5**, tag difficulty **T4**, progress % per simulator **T7**, status BEST/played |
| Aksi | Tap → halaman Intro simulator terkait |
| State | Loading · empty · error · offline (cache daftar simulator) |
| API | `GET` daftar simulator + progress · filter `?difficulty` |

---

#### Sub-halaman per simulator: INTRO (portrait) → PLAY (landscape fullscreen) → RESULT (portrait)

Aturan visual bersama:
- **Intro:** judul simulator **T1/T2** glitch, penjelasan misi **T5**, pilih/pastikan difficulty **T4**, tombol primary **T3** `> MULAI >>>` (ke Play), tombol kembali.
- **Play:** **fullscreen landscape + immersiveSticky** (status & nav bar tersembunyi), UI game-style, log/teks **T6**, tombol aksi **T3**, tanpa distraksi (bottom nav hilang).
- **Hasil:** kembali **portrait**, skor/XP **T7**, status benar/salah (Lime/Mermaid→Lime/Alert Red), defense insight **T5**, XP gain animasi, tombol `> COBA LAGI >>>` dan `> SELESAI >>>` (kembali ke H-09).
- **API semua:** `POST /simulations/{id}/start` saat masuk Play · `POST /simulations/{id}/finish` saat Result.
- **Data:** 100% dummy/fiktif — tidak ada URL/SQL/kredensial nyata.

| Kode | Halaman | Mekanisme khusus |
|---|---|---|
| **H-10** | Phishing — Intro | Pilih difficulty: Beginner 1 obvious · Intermediate 2 subtle · Advanced 3 social-engineering |
| **H-11** | Phishing — Play (landscape) | Tampil 2–3 email dummy (sender, subject, body, link shortener) · user pilih email phishing · tombol konfirmasi |
| **H-12** | Phishing — Hasil | Benar: "Email terdeteksi sebagai phishing! +XP" · Salah: "Email legitimate. Coba lagi?" · Defense insight: *sender mismatch, urgency, link shortener* · **tidak ada link bisa diklik** |
| **H-13** | Brute Force — Intro | Difficulty: 5 / 10 / adaptive attempts |
| **H-14** | Brute Force — Play (landscape) | Animasi/text sequence percobaan login berulang `attempt 1, 2, 3…` **T6** · tombol "Lihat Detail Attempt" expand log sederhana · rate-limit trigger |
| **H-15** | Brute Force — Hasil | "Rate limiting memblokir setelah X attempt. +XP" · insight: *membatasi percobaan login per sumber* |
| **H-16** | SQL Injection — Intro | Beginner: preset payload `' OR 1=1 --` · Intermediate: ketik sendiri · Advanced: multi-layer |
| **H-17** | SQL Injection — Play (landscape) | Form input dummy / preset chip · 2 kolom perbandingan: **Query Vulnerable** (Alert Red) vs **Query Protected** (Cyan) — teks statis **T6** · **tidak ada eksekusi SQL nyata** |
| **H-18** | SQL Injection — Hasil | "Query protected menggunakan parameterized statement. +XP" · insight: *parameterized/prepared statement* |
| **H-19** | Auth Attack — Intro | Beginner: password-only → MFA block · Intermediate: + session fixation · Advanced: + token theft |
| **H-20** | Auth Attack — Play (landscape) | Step-by-step alur: login → attacker bypass → MFA block → session hijack attempt → defense (token rotation, httpOnly concept) · urutan animasi bertahap |
| **H-21** | Auth Attack — Hasil | "MFA memblokir unauthorized access. +XP" · insight: *lapisan verifikasi kedua + rotasi token* |

**State global tiap simulator:** loading start API · error start (retry, jangan mulai game) · error finish (XP tetap dikirim ulang sekali) · back dari Play tanpa finish → konfirmasi keluar (data tidak disimpan / boleh disimpan sesuai aturan backend).

---

### BAGIAN E — AI TUTOR (FR-15, FR-17)

#### H-12a · Daftar Sesi Chat
| Aspek | Detail |
|---|---|
| Route | `/ai` [tab 4] |
| Orientasi | Portrait · scrollable |
| Tujuan | Riwayat sesi chat mobile + buat sesi baru |
| Konten | Judul **T2** "AI TUTOR" · tombol **T3** `+ NEW CHAT` (Cyan) · list sesi: title **T3**, last message 1 baris **T5**, timestamp **T4**, tag platform **T4** · swipe/long-press → hapus (lihat **D-02**) · caption retention **T4** "Chat otomatis dihapus setelah 30 hari" |
| Aksi | Tap sesi → H-13a · New Chat → buat sesi → langsung buka H-13a kosong |
| **Pembatasan (wajib):** | ❌ Tidak ada "Delete All"/batch select · ❌ Hanya hapus 1 sesi per 1 sesi |
| State | Loading · empty ("No chat yet, Hero! + mascot") · error · offline (list cache, kirim disabled) |
| API | `GET /chat/sessions` · `POST` sesi baru · `DELETE /chat/sessions/{id}` |

#### H-13a · Chat Room
| Aspek | Detail |
|---|---|
| Route | `/ai/session/:id` |
| Orientasi | Portrait · scrollable (auto-scroll ke bawah) |
| Tujuan | Percakapan dengan AI Tutor (FR-15) |
| **Konten:** | |
| AppBar | Back · judul sesi **T3** · opsi hapus sesi (**D-02**) |
| Area pesan | Bubble user (kanan, Cyan border) & assistant (kiri, Magenta border) — body **T5** · kode/jawaban teknis **T6** · timestamp **T4** |
| Source refs | Di bawah tiap jawaban assistant: chip **T4** `◆ SOURCE` → expand/bottom-sheet daftar referensi (judul dokumen, excerpt, module_id) |
| Feedback | 👍 / 👎 per jawaban assistant — setelah tap, state tersimpan |
| Loading | Assistant mengetik: typing dots `● ● ●` + "Security Cat is thinking..." **T4** |
| Input bar | Bawah layar: multiline input **T5** + word counter real-time **T4** (`12/200`, merah bila > 200) · tombol kirim **T3** `>` · **disabled bila > 200 kata atau kosong** |
| Fallback | Pesan aman dari backend (AI error / out-of-scope / unsafe) — tampil sebagai bubble assistant biasa + label **T4** `FALLBACK` |
| **Pembatasan:** | Teks saja · ❌ tanpa voice, image, file attachment · ❌ tanpa hapus pesan individual |
| State | Loading history · empty room (saran pertanyaan preset **T4**) · error kirim (retry 1×, pesan tetap di input) · offline (kirim disabled + banner) |
| API | `GET /chat/sessions/{id}/messages` · `POST /chat/ask` (throttle 30/menit) |

---

### BAGIAN F — PROFIL & GAMIFIKASI (FR-02, FR-12, FR-14)

#### H-14a · Profil
| Aspek | Detail |
|---|---|
| Route | `/profil` [tab 5] |
| Orientasi | Portrait · scrollable |
| Tujuan | Identitas, progress, capaian (read-only — edit profil di web) |
| **Konten per blok:** | |
| 1. Kartu identitas | Avatar default logo Security Cat · nama **T2** · email **T4** · rank title badge **T4** |
| 2. Player status | Level **T7** · XP total **T7** · XP bar segmen pill ke level berikutnya + label `0/100` **T7** · rank (Novice → Apprentice → Adept → Expert → Master) **T4** |
| 3. Stat grid | 4 kartu: Materi % · Simulator % · Badge count · Chat count — angka **T7**, label **T4** |
| 4. Progress section | Progress bar per modul & per simulator (label **T3**, bar segment, % **T7**) → link "LIHAT SEMUA" ke **H-15a** |
| 5. Badge preview | Grid mini 3 badge terbaru + link `> SEMUA BADGE >>>` → H-16a |
| 6. Aktivitas terakhir | Simulator · chat · materi terakhir (**T5** + **T4** timestamp) |
| 7 | (tidak ada edit profil, tidak ada logout di sini — logout di Settings) |
| State | Loading · offline: cached + banner **D-03** "Offline — data mungkin tidak terbaru" · error |
| API | `GET /profile` · `GET /progress` · `GET /xp-summary` · Hive cache |

#### H-15a · Progress Detail
| Aspek | Detail |
|---|---|
| Route | `/profil/progress` (atau tab dalam H-14a) |
| Tujuan | Rincian % completion per modul & per simulator |
| Konten | 2 section: **Modul** (list + bar % + status selesai) dan **Simulasi** (4 item + bar % + best score) · tag difficulty **T4** · header **T2** |
| State | Loading · empty · error |

#### H-16a · Koleksi Badge
| Aspek | Detail |
|---|---|
| Route | `/profil/badges` |
| Tujuan | Semua badge: earned vs locked (FR-12) |
| Konten | Judul **T2** "BADGE COLLECTION" · counter **T7** `earned/total` · grid **3 kolom**: earned = berwarna + glow Cyan/Lime + nama **T4** + deskripsi trigger · locked = grayscale + lock icon + teks Muted · tap badge → dialog detail (nama, trigger, tanggal) |
| State | Loading · empty · error · offline cache |
| API | `GET /badges` · push notification FCM saat badge baru (bukan di halaman ini) |

---

### BAGIAN G — SETTINGS & SISTEM

#### H-17a · Settings
| Aspek | Detail |
|---|---|
| Route | `/settings` (akses dari ikon gear di Home/AppBar) |
| Orientasi | Portrait |
| Tujuan | Preferensi & akun (PRD §3.2) |
| Konten (list panel **T3/T5**): | |
| • Toggle notifikasi | Push notification badge + AI reply (FCM) on/off |
| • Mode tampilan | **White Mode (default) / Dark Mode** — radio/switch 2 opsi, tersimpan Hive (`theme_mode`), berlaku instan |
| • Hapus cache | Aksi **Alert Red** → konfirmasi **D-0x** → bersihkan Hive |
| • Tentang app | → H-18a |
| • Versi app | `v1.0.0 (Prototype)` **T4** |
| • Logout | Tombol destruktif **T3** `> LOGOUT` → **D-01** |
| State | Loading pref · offline (toggle lokal, sync saat online) |

#### H-18a · Tentang App
| Aspek | Detail |
|---|---|
| Route | `/settings/about` |
| Konten | Logo Security Cat · nama + tagline **T4** · deskripsi singkat **T5** · kredit "Kelompok Tacet Discord" **T4** · referensi SKPL v2.5 · link (opsional) ke versi web |
| State | Static |

---

## 5. DIALOG, OVERLAY & STATE GLOBAL

### 5.1 Dialog / Overlay
| Kode | Nama | Isi |
|---|---|---|
| **D-01** | Konfirmasi Logout | "Keluar dari akun?" · tombol `> YA, LOGOUT` (Alert Red) & `BATAL` · aksi: revoke token server + hapus local storage → `/login` |
| **D-02** | Hapus Sesi Chat | "Hapus sesi ini? Tindakan tidak bisa dibatalkan." · `> HAPUS` / `BATAL` · hapus 1 sesi → refresh list · ❌ tanpa opsi batch |
| **D-03** | Banner Offline | Persistent banner atas (Muted/Alert Red) "Offline — data mungkin tidak terbaru" saat `connectivity = off` |
| **D-04** | Sesi Berakhir | Alert saat refresh token gagal → redirect `/login` |
| **D-05** | Keluar Simulasi | Konfirmasi saat back dari Play sebelum finish |
| **D-06** | Detail Badge | Nama, deskripsi trigger, tanggal earned |
| **D-07** | Source Refs Sheet | Bottom sheet: daftar referensi jawaban AI (judul, excerpt **T5/T6**, module_id **T4**) |

### 5.2 State yang wajib disiapkan per halaman
| State | Keterangan |
|---|---|
| **S-Loading** | Skeleton / typing dots `● ● ●` + mascot |
| **S-Empty** | Ilustrasi Security Cat + "No data yet, Hero!" **T4** + CTA |
| **S-Error** | Pesan **T4** Alert Red + tombol `> RETRY` |
| **S-Offline** | Data cache Hive + banner **D-03**; aksi tulis dinonaktifkan |
| **S-Unauthorized** | 401 → refresh → jika gagal → `/login` + **D-04** |

### 5.3 Notifikasi (bukan halaman, tapi menembak halaman)
| Event FCM | Aksi |
|---|---|
| Badge baru | Tap notif → `/profil/badges` (H-16a) |
| Balasan AI selesai | Tap notif → `/ai/session/:id` (Chat Room) |
| Level up | ❌ Tidak ada notifikasi (keputusan PRD) |

---

## 6. RINGKASAN JUMLAH HALAMAN

| Bagian | Halaman (H) | Jumlah |
|---|---|---|
| Entry & Auth | Splash, Onboarding, Login, Register | **4** |
| Shell & Home | Main Shell (bottom nav), Home/Dashboard | **2** |
| Materi | Daftar Modul, Detail Modul | **2** |
| Simulasi | Hub + 4 simulator × (Intro/Play/Result) | **13** |
| AI Tutor | Daftar Sesi, Chat Room | **2** |
| Profil & Gamifikasi | Profil, Progress Detail, Badge Collection | **3** |
| Settings | Settings, Tentang App | **2** |
| Dialog/Overlay | D-01…D-07 | **7** |
| **TOTAL** | | **28 halaman/screen + 7 dialog** |

> Catatan: jika Progress Detail dibuat inline tab di Profil (bukan rute terpisah), total screen inti = 27.

---

## 7. URUTAN PRIORITAS PEMBUATAN (4 hari prototype)

| Hari | Halaman | Alasan |
|---|---|---|
| **H-1** | Design system (theme, token font T1–T7, komponen tombol/card/bar) → H-01, H-02, H-03, H-04, H-05 shell, H-06 Home | Fondasi + flow auth wajib jalan dulu |
| **H-2** | H-07, H-08 Materi · H-14a Profil, H-15a, H-16a Badge · H-17a Settings, H-18a | Konten statis + gamifikasi (API paling sederhana) |
| **H-3** | H-09 Hub + 12 sub-halaman simulator (mulai Phishing dulu, sisanya template berulang) | Bagian paling berat (orientasi + immersive mode) |
| **H-4** | H-12a Daftar Chat, H-13a Chat Room + D-07 · semua dialog D-01…D-06 · state offline/empty/error · FCM notif · QA acceptance criteria PRD §7 | Integrasi AI + polish + testing |

**Definisi selesai per halaman (dari PRD §24/§25):** semua state ada · navigasi jalan · font sesuai token §2.2 · tap-target ≥ 48dp · acceptance criteria FR terkait terpenuhi.

---

## 8. CHECKLIST VERIFIKASI DESAIN (sebelum dev)

- [ ] Heading/angka/label memakai T1/T2/T7 (pixel) atau T3/T4 (Share Tech Mono); body panjang pakai Inter/Roboto Mono (T5/T6)
- [ ] Tombol utama: prefix `>` + suffix `>>>`, uppercase, border siku, ≥ 48dp
- [ ] White mode adalah default sejak install; dark mode hanya berpindah lewat toggle Settings dan tetap teringat (Hive) setelah restart
- [ ] Aksen neon (Cyan/Magenta/Lime) identik di kedua mode; hanya background/surface/text yang bertukar
- [ ] Semua teks & ikon pengguna terbaca di kedua mode (kontras WCAG AA)
- [ ] Bottom nav 5 tab, muncul hanya di tab utama
- [ ] Hanya simulator Play yang landscape fullscreen; sisanya portrait
- [ ] Tag difficulty konsisten: Beginner=Cyan, Intermediate=Magenta, Advanced=Lime
- [ ] Tidak ada fitur out-of-scope: edit profil, download materi, voice, batch delete, hapus pesan individual
