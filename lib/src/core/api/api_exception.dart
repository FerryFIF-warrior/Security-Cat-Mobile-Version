/// Error API yang sudah dipetakan ke pesan yang aman ditampilkan.
class ApiException implements Exception {
  final String message;

  /// Pesan validasi per field (422); nama field mengikuti backend.
  final Map<String, String> fieldErrors;

  /// True bila token ditolak server (401) dan token lokal sudah dihapus.
  final bool sessionExpired;

  const ApiException(
    this.message, {
    this.fieldErrors = const {},
    this.sessionExpired = false,
  });

  @override
  String toString() => message;
}
