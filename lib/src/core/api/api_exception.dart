/// Error API yang sudah dipetakan ke pesan yang aman ditampilkan.
class ApiException implements Exception {
  final String message;

  /// Pesan validasi per field (422); nama field mengikuti backend.
  final Map<String, String> fieldErrors;

  /// True bila token ditolak server (401) dan token lokal sudah dihapus.
  final bool sessionExpired;

  /// True bila server tidak terjangkau / error 5xx — dipakai chat untuk
  /// memilih fallback lokal berlabel OFFLINE.
  final bool offline;

  /// HTTP status asli dari server; null bila gagal sebelum ada response.
  final int? statusCode;

  const ApiException(
    this.message, {
    this.fieldErrors = const {},
    this.sessionExpired = false,
    this.offline = false,
    this.statusCode,
  });

  @override
  String toString() => message;
}
