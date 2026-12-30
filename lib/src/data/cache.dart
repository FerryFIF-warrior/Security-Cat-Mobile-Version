/// Metadata cache offline: waktu respons server dan payload mentahnya.
class CacheEntry {
  final DateTime cachedAt;
  final Object? payload;

  const CacheEntry(this.cachedAt, this.payload);
}

/// Data provider beserta status basi; `stale` true berarti berasal dari cache
/// setelah refresh jaringan gagal (PRD-06).
class Cached<T> {
  final T data;
  final DateTime cachedAt;
  final bool stale;

  const Cached(this.data, this.cachedAt, {this.stale = false});

  Cached<T> asStale() => Cached(data, cachedAt, stale: true);
}
