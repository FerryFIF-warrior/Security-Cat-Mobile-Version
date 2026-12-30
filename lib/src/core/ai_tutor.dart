import '../data/models.dart';

class AiReply {
  final String text;
  final List<SourceRef> sources;
  final bool fallback;
  const AiReply(this.text, {this.sources = const [], this.fallback = false});
}

int wordCount(String text) =>
    text.trim().isEmpty ? 0 : text.trim().split(RegExp(r'\s+')).length;

/// Local stand-in for the Flask RAG endpoint (PRD §5.3). Same guardrails:
/// allowlist topics, out-of-scope fallback, max 200 words.
class AiTutor {
  static const limit = 200;

  static const _offTopic = [
    'resep', 'masak', 'politik', 'presiden', 'cuaca', 'lagu', 'film',
    'bokep', 'judi', 'saham', 'crypto', 'sadap', 'ddos', 'virus',
    'hack akun', 'hack wifi', 'hack facebook', 'hack instagram',
  ];

  static AiReply reply(String prompt, List<LearningModule> modules) {
    final q = prompt.toLowerCase();

    SourceRef ref(String id) {
      if (modules.isEmpty) {
        return const SourceRef(
          title: 'Materi',
          excerpt: 'Materi belum tersimpan di perangkat.',
          moduleId: '',
        );
      }
      final m = modules.firstWhere((m) => m.id == id, orElse: () => modules.first);
      return SourceRef(
        title: m.title,
        excerpt: m.summary,
        moduleId: m.id,
      );
    }

    if (_offTopic.any(q.contains)) {
      return const AiReply(
        'Aku cuma bisa bantu topik keamanan siber. Coba tanya soal SQL injection, phishing, atau token sesi. '
        'Untuk hal di luar itu, aku tidak punya sumber yang bisa dipertanggungjawabkan.',
        fallback: true,
      );
    }

    if (q.contains('halo') || q.contains('hai') || q.contains('hi ')) {
      return const AiReply(
        'Halo, Hero. Aku bisa menjelaskan materi Security Cat, dari SQL injection sampai MFA. '
        'Sebutkan topik yang sedang kamu baca, nanti aku sertakan sumber modulnya.',
      );
    }

    if (RegExp(r'sql|sqli|injeksi|injection|query|parameter|prepared|statement').hasMatch(q)) {
      return AiReply(
        'SQL injection terjadi saat input digabung ke dalam teks query, sehingga database membaca bagian input sebagai perintah. '
        'Perbaikannya bukan menyaring karakter, tapi parameterized statement: perintah dan nilai dikirim terpisah, jadi tanda kutip di input tetap dianggap data. '
        'Di simulator SQL Injection kamu bisa melihat bedanya: query kiri berubah mengikuti input, query kanan tetap berparameter.',
        sources: [ref('m01'), ref('m07')],
      );
    }

    if (RegExp(r'phish|email|tautan|link').hasMatch(q)) {
      return AiReply(
        'Tiga sinyal phishing yang paling sering muncul: domain pengirim yang mirip, desakan waktu yang pendek, dan tautan pendek yang menyembunyikan tujuan. '
        'Biasakan tidak masuk lewat tautan email. Ketik alamat situs sendiri, atau pakai bookmark. '
        'Sumber lengkapnya ada di modul Phishing yang Meyakinkan.',
        sources: [ref('m02')],
      );
    }

    if (RegExp(r'brute|tebak|rate limit|429').hasMatch(q)) {
      return AiReply(
        'Brute force mencoba banyak password sampai satu berhasil. Yang membuatnya mahal adalah batas percobaan: setelah beberapa kali gagal, server membalas 429 dan menolak percobaan berikutnya. '
        'Rate limit bukan pengganti password kuat atau MFA, tapi menutup celah yang berbeda. Coba simulator Brute Force untuk melihat ambangnya.',
        sources: [ref('m04')],
      );
    }

    if (RegExp(r'hash|password|enkripsi|salt|bcrypt').hasMatch(q)) {
      return AiReply(
        'Hashing satu arah: hasilnya tidak bisa dikembalikan menjadi password asli, jadi database menyimpan hash. '
        'Enkripsi bisa dibuka lagi dengan kunci, dan salt adalah nilai acak yang membuat dua password sama menghasilkan hash berbeda. '
        'Untuk password, pakai algoritma lambat yang memang dirancang untuk itu, seperti argon2 atau bcrypt.',
        sources: [ref('m03')],
      );
    }

    if (RegExp(r'mfa|2fa|otp|autentikasi|auth').hasMatch(q)) {
      return AiReply(
        'MFA menambahkan faktor kedua setelah password, misalnya kode dari aplikasi authenticator. '
        'Kalau password bocor, penyerang masih tertahan di langkah verifikasi kedua. '
        'Rotasi token saat login menutup celah lain: token lama tidak lagi berlaku. Keduanya terlihat di simulator Auth Attack.',
        sources: [ref('m06'), ref('m05')],
      );
    }

    if (RegExp(r'token|sesi|session|cookie|jwt').hasMatch(q)) {
      return AiReply(
        'Setelah login, server memberi token atau cookie sesi. Kalau penanda itu dicuri, penyerang tidak perlu tahu passwordmu. '
        'Pertahanannya: rotasi token setiap login, cookie httpOnly, masa berlaku pendek untuk access token, dan refresh token terpisah. '
        'Session fixation ditutup dengan mengganti session ID tepat setelah login.',
        sources: [ref('m05')],
      );
    }

    if (RegExp(r'api|mobile|aplikasi').hasMatch(q)) {
      return AiReply(
        'Di aplikasi mobile, token disimpan di secure storage, bukan penyimpanan biasa. '
        'API key layanan AI tetap di server, tidak pernah dikirim ke client. '
        'Endpoint tetap harus memeriksa otorisasi per objek, karena menyembunyikan tombol di UI bukan kontrol keamanan.',
        sources: [ref('m08')],
      );
    }

    return AiReply(
      'Aku belum menemukan modul yang persis cocok. Coba sebutkan topiknya lebih spesifik, misalnya SQL injection, phishing, brute force, hashing, MFA, atau token sesi. '
      'Aku hanya menjawab berdasarkan materi Security Cat, jadi jawabannya bisa kamu periksa ulang di modul.',
      sources: [ref('m01')],
      fallback: true,
    );
  }
}
