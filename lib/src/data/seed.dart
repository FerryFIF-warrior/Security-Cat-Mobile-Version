import 'models.dart';

/// Bundled prototype content. The Laravel API in PRD §5.2 serves the same shapes;
/// replace these getters with Dio calls when the backend is reachable.
class Seed {
  static Profile profile() =>
      Profile(name: 'Rinjani', email: 'rinjani@kampus.ac.id', totalXp: 3250);

  static final DateTime _now = DateTime.now();

  static List<LearningModule> modules() => [
    LearningModule(
      id: 'm01',
      number: 1,
      title: 'Dasar SQL Injection',
      summary: 'Kenapa satu tanda kutip di kolom login bisa membuka seluruh tabel.',
      difficulty: Difficulty.beginner,
      minutes: 6,
      readProgress: 100,
      markedDone: true,
      sections: [
        const ModuleSection(paragraphs: [
          'SQL injection terjadi saat input pengguna disisipkan langsung ke dalam perintah SQL, bukan dikirim sebagai nilai terpisah. Database lalu membaca bagian input itu sebagai perintah, bukan sebagai teks biasa.',
        ], steps: [
          ModuleStep('Input diterima', 'Kolom email dan password dikirim ke server sebagai teks biasa.'),
          ModuleStep('Query disusun', 'Nilai input ditempel ke string SQL dengan penggabungan teks.'),
          ModuleStep('Database menjalankan', 'Apa pun yang terbaca sebagai perintah ikut dijalankan.'),
        ]),
        ModuleSection(
          heading: 'Query yang rentan',
          paragraphs: [
            'Perhatikan query berikut. Nilai dari form masuk ke string yang sama dengan perintahnya.',
          ],
          code: const CodeBlock(
            title: 'Query rentan',
            code: "SELECT * FROM users\nWHERE email = '\$email'\n  AND password = '\$password';",
          ),
        ),
        ModuleSection(
          heading: 'Query yang aman',
          paragraphs: [
            "Parameterized statement mengirim perintah dan nilai secara terpisah. Database sudah tahu bahwa nilai email adalah data, jadi tanda kutip di dalamnya tidak pernah berubah menjadi perintah.",
            "Dengan cara ini, input ' OR 1=1 -- diperlakukan sebagai alamat email yang tidak ditemukan, bukan sebagai kondisi yang selalu benar.",
          ],
          code: const CodeBlock(
            title: 'Parameterized statement',
            code: 'SELECT * FROM users\nWHERE email = ?\n  AND password = ?;',
            safe: true,
          ),
        ),
        const ModuleSection(
          heading: 'Yang perlu diingat',
          paragraphs: [
            'Validasi input membantu, tetapi tidak bisa menggantikan parameterized statement.',
            'Jangan tampilkan pesan error SQL ke pengguna. Catat di server saja.',
            'Akun database aplikasi cukup diberi hak yang benar-benar dipakai.',
          ],
        ),
      ],
    ),
    LearningModule(
      id: 'm02',
      number: 2,
      title: 'Phishing yang Meyakinkan',
      summary: 'Tiga sinyal yang paling sering muncul di email palsu.',
      difficulty: Difficulty.beginner,
      minutes: 5,
      readProgress: 100,
      markedDone: true,
      sections: const [
        ModuleSection(paragraphs: [
          'Phishing bekerja dengan meniru tampilan dan nada pengirim yang kamu percaya. Yang membedakannya jarang berupa ejaan buruk; lebih sering berupa detail kecil pada alamat pengirim dan tautan.',
        ], steps: [
          ModuleStep('Sender mismatch', 'Domain mirip bukan domain sama. Baca bagian setelah tanda @ sampai habis.'),
          ModuleStep('Urgency', 'Batas waktu pendek dipakai untuk memaksa keputusan cepat.'),
          ModuleStep('Link shortener', 'Tautan pendek menyembunyikan tujuan akhir.'),
        ]),
        ModuleSection(
          heading: 'Kebiasaan yang menutup celah',
          paragraphs: [
            'Jangan masuk lewat tautan email. Ketik alamat situs sendiri atau pakai bookmark.',
            'Aktifkan MFA supaya password yang sudah bocor tidak langsung berarti akun diambil alih.',
          ],
        ),
      ],
    ),
    LearningModule(
      id: 'm03',
      number: 3,
      title: 'Password dan Hashing',
      summary: 'Bedanya enkripsi, hashing, dan salt, tanpa istilah yang membingungkan.',
      difficulty: Difficulty.beginner,
      minutes: 7,
      readProgress: 100,
      markedDone: true,
      sections: const [
        ModuleSection(paragraphs: [
          'Enkripsi bisa dibuka lagi dengan kunci. Hashing satu arah: hasilnya tidak bisa dikembalikan menjadi password asli. Karena itu database menyimpan hash, bukan password.',
          'Salt adalah nilai acak yang ditambahkan sebelum hashing. Tanpa salt, dua pengguna dengan password sama akan punya hash sama, dan satu tabel rainbow bisa membuka keduanya.',
        ]),
        ModuleSection(
          heading: 'Aturan praktis',
          paragraphs: [
            'Pakai algoritma lambat yang memang dirancang untuk password, seperti argon2 atau bcrypt.',
            'Jangan pernah membuat algoritma hash sendiri, dan jangan mengirim password lewat email.',
          ],
        ),
      ],
    ),
    LearningModule(
      id: 'm04',
      number: 4,
      title: 'Brute Force dan Rate Limit',
      summary: 'Kenapa batas percobaan login lebih menentukan daripada panjang password.',
      difficulty: Difficulty.intermediate,
      minutes: 8,
      readProgress: 0,
      sections: const [
        ModuleSection(paragraphs: [
          'Brute force mencoba banyak kombinasi password sampai satu berhasil. Yang membuatnya mahal bukan kerumitan tiap tebakan, tetapi waktu dan jumlah permintaan yang harus dikirim.',
          'Rate limiting membatasi jumlah percobaan dari satu sumber dalam satu jendela waktu. Setelah batas tercapai, server membalas 429 dan menolak percobaan berikutnya.',
        ]),
        ModuleSection(
          heading: 'Kenapa 429 penting',
          paragraphs: [
            'Tanpa batas, penyerang bisa mencoba jutaan kombinasi. Dengan batas enam percobaan per menit, satu akun butuh waktu yang tidak masuk akal untuk ditebak.',
            'Rate limit bukan pengganti password kuat atau MFA. Ketiganya menutup celah yang berbeda.',
          ],
        ),
      ],
    ),
    LearningModule(
      id: 'm05',
      number: 5,
      title: 'Sesi, Cookie, dan Token',
      summary: 'Cara sesi dicuri, dan kenapa rotasi token menutup celahnya.',
      difficulty: Difficulty.intermediate,
      minutes: 9,
      readProgress: 40,
      sections: const [
        ModuleSection(paragraphs: [
          'Setelah login, server memberi penanda bahwa permintaan berikutnya berasal dari kamu: cookie sesi atau token. Kalau penanda itu dicuri, penyerang tidak perlu tahu passwordmu.',
          'Session fixation terjadi saat penyerang menanam session ID sebelum korban masuk, lalu memakai ID yang sama setelah korban login.',
        ]),
        ModuleSection(
          heading: 'Pertahanan',
          paragraphs: [
            'Rotasi token setiap login membuat token lama tidak berlaku. Cookie httpOnly mencegah JavaScript membaca token sesi.',
            'Beri batas waktu token akses dan gunakan refresh token terpisah, seperti pola Sanctum di backend aplikasi ini.',
          ],
        ),
      ],
    ),
    LearningModule(
      id: 'm06',
      number: 6,
      title: 'MFA Tanpa Drama',
      summary: 'Lapisan verifikasi kedua: kapan membantu, kapan justru merepotkan.',
      difficulty: Difficulty.intermediate,
      minutes: 6,
      readProgress: 100,
      markedDone: true,
      sections: const [
        ModuleSection(paragraphs: [
          'MFA menambahkan faktor kedua setelah password: sesuatu yang kamu punya, seperti kode dari aplikasi authenticator. Password yang bocor saja tidak cukup untuk masuk.',
          'Kode berbasis waktu berumur pendek, jadi kode yang tertangkap tidak berguna lama. Ini yang membuat MFA menahan brute force dan credential stuffing.',
        ]),
        ModuleSection(
          heading: 'Catatan penerapan',
          paragraphs: [
            'Sediakan kode pemulihan dan siapkan jalur kalau perangkat hilang.',
            'Jangan memakai SMS sebagai satu-satunya faktor kedua kalau ada pilihan yang lebih kuat.',
          ],
        ),
      ],
    ),
    LearningModule(
      id: 'm07',
      number: 7,
      title: 'SQL Injection Tingkat Lanjut',
      summary: 'Blind injection dan union query, dibaca sebagai pola, bukan hafalan.',
      difficulty: Difficulty.advanced,
      minutes: 12,
      readProgress: 0,
      sections: const [
        ModuleSection(paragraphs: [
          'Blind injection dipakai saat halaman tidak menampilkan hasil query. Penyerang menyimpulkan isi database dari perbedaan respons benar dan salah.',
          'Union query menambahkan hasil query lain ke hasil yang sah, selama jumlah dan tipe kolomnya cocok.',
        ], steps: [
          ModuleStep('Petakan kolom', 'Tentukan jumlah kolom lewat error atau urutan ORDER BY.'),
          ModuleStep('Cari titik tampil', 'Cari kolom yang isinya muncul di halaman.'),
          ModuleStep('Ambil data', 'Susun UNION SELECT dengan tipe yang sesuai.'),
        ]),
        ModuleSection(
          heading: 'Pertahanan',
          paragraphs: [
            'Parameterized statement menutup semua varian di atas karena bentuk query tidak pernah berubah.',
            'Hak akses database yang minimal membatasi kerusakan kalau satu query lolos.',
          ],
        ),
      ],
    ),
    LearningModule(
      id: 'm08',
      number: 8,
      title: 'Keamanan API Mobile',
      summary: 'Token di perangkat, penyadapan lalu lintas, dan salah konfigurasi yang sering lolos.',
      difficulty: Difficulty.advanced,
      minutes: 10,
      readProgress: 0,
      sections: const [
        ModuleSection(paragraphs: [
          'Aplikasi mobile menyimpan token di perangkat. Kalau disimpan di tempat biasa, aplikasi lain atau salinan cadangan bisa membacanya. Simpan token di secure storage dan jangan pernah menaruh API key LLM di client.',
        ]),
        ModuleSection(
          heading: 'Yang sering terlewat',
          paragraphs: [
            'Endpoint yang hanya menyembunyikan tombol di UI tetap bisa dipanggil langsung.',
            'Certificate pinning membantu, tetapi validasi otorisasi per objek tetap wajib di server.',
            'Rate limit pada endpoint chat mencegah penyalahgunaan biaya AI.',
          ],
        ),
      ],
    ),
  ];

  static List<SimInfo> sims() => [
    SimInfo(
      key: 'phishing',
      title: 'Phishing',
      desc: 'Tiga email masuk. Pilih satu yang paling mencurigakan.',
      difficulty: Difficulty.beginner,
      meta: '3 email · 5 menit',
      mission:
          'Kotak masukmu berisi tiga email. Dua asli, satu palsu. Tugasmu menemukan yang palsu sebelum tautannya diklik.',
      howTo: const [
        ModuleStep('Periksa pengirim', 'Alamat domain yang mirip bukan berarti sama. Baca huruf per huruf.'),
        ModuleStep('Baca nada dan tautan', 'Desakan waktu, ancaman akun diblokir, dan tautan pendek biasanya jadi tanda pertama.'),
        ModuleStep('Konfirmasi pilihan', 'Satu email dipilih, lalu hasil dan insight pertahanan muncul.'),
      ],
      insights: const [
        'Sender mismatch — domain yang mirip bukan domain yang sama.',
        'Urgency — batas waktu pendek adalah alat tekanan, bukan alasan buru-buru.',
        'Link shortener — ketik alamat situs sendiri, jangan lewat tautan email.',
      ],
      notifMission: 'Semua email, domain, dan tautan di sini fiktif. Tidak ada yang bisa diklik.',
      progress: 100,
      best: 90,
    ),
    SimInfo(
      key: 'bruteforce',
      title: 'Brute Force',
      desc: 'Tebakan password berulang sampai rate limit menutup pintu.',
      difficulty: Difficulty.intermediate,
      meta: '6 percobaan · 6 menit',
      mission:
          'Kirim percobaan login berulang ke target dummy. Amati kapan server berhenti menjawab dan mengapa itu penting.',
      howTo: const [
        ModuleStep('Mulai percobaan', 'Setiap tekan COBA LOGIN mengirim satu permintaan ke endpoint dummy.'),
        ModuleStep('Baca log', 'Perhatikan kode balasan. 401 berarti salah, 429 berarti dibatasi.'),
        ModuleStep('Lihat hasil', 'Setelah rate limit aktif, hasil dan insight muncul.'),
      ],
      insights: const [
        'Rate limiting membatasi percobaan login dari satu sumber dalam waktu tertentu.',
        'Batas percobaan membuat tebakan massal tidak lagi murah.',
        'Rate limit melengkapi password kuat dan MFA, bukan menggantikannya.',
      ],
      notifMission: 'Kredensial di layar ini fiktif. Tidak ada sistem nyata yang dihubungi.',
      progress: 66,
      best: 70,
    ),
    SimInfo(
      key: 'sqli',
      title: 'SQL Injection',
      desc: 'Bandingkan query rentan dengan query berparameter, berdampingan.',
      difficulty: Difficulty.advanced,
      meta: '2 query · 8 menit',
      mission:
          'Masukkan payload ke form dummy, lalu bandingkan query rentan dengan query protected. Tidak ada SQL yang dieksekusi.',
      howTo: const [
        ModuleStep('Pilih payload', 'Pakai preset atau ketik sendiri di kolom email.'),
        ModuleStep('Bandingkan query', 'Kolom kiri berubah mengikuti input; kolom kanan tetap berparameter.'),
        ModuleStep('Simpulkan', 'Lihat kenapa bentuk query tetap sama meski input berubah.'),
      ],
      insights: const [
        'Parameterized query / prepared statement mencegah manipulasi bentuk query.',
        'Query di layar ini teks statis. Tidak ada database yang dijalankan.',
        'Validasi karakter saja tidak cukup untuk menutup celah.',
      ],
      notifMission: 'Semua query adalah teks statis. Tidak ada eksekusi SQL nyata.',
      progress: 33,
      best: 100,
    ),
    SimInfo(
      key: 'authattack',
      title: 'Auth Attack',
      desc: 'Ikuti alur login, bypass, lalu lihat MFA menutup jalan penyerang.',
      difficulty: Difficulty.advanced,
      meta: '5 langkah · 7 menit',
      mission:
          'Ikuti lima langkah alur serangan terhadap autentikasi. Setiap langkah menunjukkan pertahanan yang aktif.',
      howTo: const [
        ModuleStep('Ikuti alur', 'Tekan LANJUT untuk membuka langkah berikutnya.'),
        ModuleStep('Amati pertahanan', 'Panel status menampilkan MFA, rotasi token, dan sesi lama.'),
        ModuleStep('Selesaikan', 'Setelah langkah kelima, hasil dan insight muncul.'),
      ],
      insights: const [
        'MFA menambahkan lapisan verifikasi kedua di atas password.',
        'Rotasi token setelah login membuat token lama tidak berlaku.',
        'Sesi yang terikat perangkat mempersulit pemakaian ulang token curian.',
      ],
      notifMission: 'Panel hanya menampilkan status alur. Tidak ada token atau cookie sungguhan.',
      progress: 0,
    ),
  ];

  static List<BadgeItem> badges() => [
    BadgeItem(name: 'Rookie', glyph: '★', trigger: 'Selesaikan simulator pertama kali.', shortTrigger: 'Simulator pertama', earned: true, earnedOn: '6 November 2026'),
    BadgeItem(name: 'Bookworm', glyph: '✦', trigger: 'Selesaikan tiga modul materi.', shortTrigger: 'Tiga modul selesai', earned: true, earnedOn: '6 November 2026'),
    BadgeItem(name: 'Trial Run', glyph: '◆', trigger: 'Coba keempat simulator, meski belum selesai.', shortTrigger: 'Empat simulator dicoba', lime: true, earned: true, earnedOn: '7 November 2026'),
    BadgeItem(name: 'Streak 3', glyph: '▲', trigger: 'Belajar tiga hari berturut-turut.', shortTrigger: 'Tiga hari beruntun', earned: true, earnedOn: '7 November 2026'),
    BadgeItem(name: 'Curious', glyph: '●', trigger: 'Kirim sepuluh pertanyaan ke AI Tutor.', shortTrigger: 'Sepuluh pertanyaan', earned: true, earnedOn: '8 November 2026'),
    BadgeItem(name: 'Guardian', glyph: '✚', trigger: 'Selesaikan satu simulasi tanpa jawaban salah.', shortTrigger: 'Tanpa salah sekali', lime: true, earned: true, earnedOn: '8 November 2026'),
    BadgeItem(name: 'Level 10', glyph: '', trigger: 'Capai level 10.', shortTrigger: 'Capai level 10'),
    BadgeItem(name: 'Perfectionist', glyph: '', trigger: 'Skor 100 di tiga simulator.', shortTrigger: 'Skor 100 di tiga simulator'),
    BadgeItem(name: 'Marathon', glyph: '', trigger: 'Baca delapan modul.', shortTrigger: 'Baca delapan modul'),
    BadgeItem(name: 'Night Owl', glyph: '', trigger: 'Belajar lewat tengah malam.', shortTrigger: 'Belajar lewat tengah malam'),
    BadgeItem(name: 'Master', glyph: '', trigger: 'Capai rank Master.', shortTrigger: 'Capai rank Master'),
    BadgeItem(name: 'Collector', glyph: '', trigger: 'Kumpulkan semua badge.', shortTrigger: 'Kumpulkan semua badge'),
  ];

  static List<ChatSession> sessions() => [
    ChatSession(
      id: 's1',
      title: 'Parameterized Statement',
      updatedAt: _now.subtract(const Duration(hours: 2)),
      messages: [
        ChatMessage(
          text: 'Kalau aku pakai parameterized statement, kenapa tanda kutip di input nggak bisa jadi perintah?',
          fromUser: true,
          time: _now.subtract(const Duration(hours: 2, minutes: 4)),
        ),
        ChatMessage(
          text: 'Karena perintah dan nilainya dikirim terpisah. Database sudah tahu bahwa email adalah data, jadi tanda kutip di dalamnya tidak pernah dibaca sebagai SQL. Yang berubah hanya nilai yang dicari, bukan bentuk query-nya.',
          fromUser: false,
          time: _now.subtract(const Duration(hours: 2, minutes: 3)),
          sources: const [
            SourceRef(
              title: 'Dasar SQL Injection',
              excerpt: 'Parameterized statement mengirim perintah dan nilai terpisah, jadi tanda kutip di input tidak berubah menjadi perintah.',
              moduleId: 'MODUL 01 · BEGINNER',
            ),
            SourceRef(
              title: 'SQL Injection Tingkat Lanjut',
              excerpt: 'Blind injection dan union query: kenapa validasi karakter saja tidak cukup menutup celah.',
              moduleId: 'MODUL 07 · ADVANCED',
            ),
          ],
        ),
        ChatMessage(
          text: 'Terus yang salah itu yang mana?',
          fromUser: true,
          time: _now.subtract(const Duration(hours: 2, minutes: 2)),
        ),
        ChatMessage(
          text: "Yang salah adalah menyambung teks: WHERE email = '\$email' disusun dengan penggabungan string, jadi input ikut menjadi bagian perintah. Perbaikan paling murah adalah prepared statement, bukan menyaring karakter.",
          fromUser: false,
          time: _now.subtract(const Duration(hours: 2, minutes: 1)),
          sources: const [
            SourceRef(
              title: 'Dasar SQL Injection',
              excerpt: 'Nilai input ditempel ke string SQL dengan penggabungan teks, sehingga database membaca input sebagai perintah.',
              moduleId: 'MODUL 01 · BEGINNER',
            ),
          ],
        ),
        ChatMessage(
          text: 'Aku cuma bisa bantu topik keamanan siber. Coba tanya soal SQL injection, phishing, atau token sesi.',
          fromUser: false,
          time: _now.subtract(const Duration(hours: 2)),
          fallback: true,
        ),
      ],
    ),
    ChatSession(
      id: 's2',
      title: 'Hashing dan Enkripsi',
      updatedAt: _now.subtract(const Duration(days: 1, hours: 3)),
      messages: [
        ChatMessage(text: 'Apa bedanya hashing dan enkripsi?', fromUser: true, time: _now.subtract(const Duration(days: 1, hours: 3, minutes: 2))),
        ChatMessage(
          text: 'Hashing satu arah: hasilnya tidak bisa dikembalikan. Enkripsi dua arah: bisa dibuka lagi dengan kunci. Password disimpan sebagai hash, bukan hasil enkripsi.',
          fromUser: false,
          time: _now.subtract(const Duration(days: 1, hours: 3)),
          sources: const [
            SourceRef(
              title: 'Password dan Hashing',
              excerpt: 'Hashing satu arah, enkripsi bisa dibuka dengan kunci. Database menyimpan hash, bukan password.',
              moduleId: 'MODUL 03 · BEGINNER',
            ),
          ],
        ),
      ],
    ),
    ChatSession(
      id: 's3',
      title: 'MFA Menahan Brute Force',
      updatedAt: _now.subtract(const Duration(days: 3)),
      platform: 'web',
      messages: [
        ChatMessage(text: 'Kalau sudah ada rate limit, masih perlu MFA?', fromUser: true, time: _now.subtract(const Duration(days: 3, minutes: 3))),
        ChatMessage(
          text: 'Perlu. Rate limit menahan tebakan, MFA menahan password yang sudah bocor. Dua celah yang berbeda, jadi dua lapisan yang berbeda.',
          fromUser: false,
          time: _now.subtract(const Duration(days: 3)),
          sources: const [
            SourceRef(
              title: 'MFA Tanpa Drama',
              excerpt: 'MFA menambahkan faktor kedua sehingga password yang bocor saja tidak cukup untuk masuk.',
              moduleId: 'MODUL 06 · INTERMEDIATE',
            ),
          ],
        ),
      ],
    ),
    ChatSession(
      id: 's4',
      title: 'Session Fixation',
      updatedAt: _now.subtract(const Duration(days: 5)),
      messages: [
        ChatMessage(text: 'Session fixation itu apa, dan bagaimana menutupnya?', fromUser: true, time: _now.subtract(const Duration(days: 5, minutes: 2))),
        ChatMessage(
          text: 'Penyerang menanam session ID sebelum korban masuk, lalu memakai ID itu setelah korban login. Rotasi session ID saat login membuat ID lama tidak berlaku.',
          fromUser: false,
          time: _now.subtract(const Duration(days: 5)),
          sources: const [
            SourceRef(
              title: 'Sesi, Cookie, dan Token',
              excerpt: 'Rotasi token setiap login membuat token lama tidak berlaku dan menutup session fixation.',
              moduleId: 'MODUL 05 · INTERMEDIATE',
            ),
          ],
        ),
      ],
    ),
    ChatSession(
      id: 's5',
      title: 'Modul Setelah SQL Injection',
      updatedAt: _now.subtract(const Duration(days: 8)),
      platform: 'web',
      messages: [
        ChatMessage(text: 'Setelah modul Dasar SQL Injection, enaknya lanjut ke mana?', fromUser: true, time: _now.subtract(const Duration(days: 8, minutes: 2))),
        ChatMessage(
          text: 'Lanjut ke Sesi, Cookie, dan Token supaya paham cara sesi dicuri, lalu simulator Auth Attack untuk melihat pertahanannya bekerja.',
          fromUser: false,
          time: _now.subtract(const Duration(days: 8)),
          sources: const [
            SourceRef(
              title: 'Sesi, Cookie, dan Token',
              excerpt: 'Cara sesi dicuri, dan kenapa rotasi token menutup celahnya.',
              moduleId: 'MODUL 05 · INTERMEDIATE',
            ),
          ],
        ),
      ],
    ),
  ];

  static List<ActivityItem> activities() => [
    ActivityItem(text: 'Simulasi Phishing selesai · +90 XP', time: _now.subtract(const Duration(hours: 2)), kind: ActivityKind.simulation),
    ActivityItem(text: 'Materi: Dasar SQL Injection', time: _now.subtract(const Duration(days: 1, hours: 4)), kind: ActivityKind.material),
    ActivityItem(text: 'Tanya AI: cara kerja MFA', time: _now.subtract(const Duration(days: 4)), kind: ActivityKind.chat),
  ];
}
