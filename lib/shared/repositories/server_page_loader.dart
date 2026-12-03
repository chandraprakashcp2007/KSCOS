/// Loads a complete result in bounded server-side pages and removes duplicate
/// identities that can appear when records change during offset pagination.
Future<List<T>> fetchAllServerPages<T>({
  required Future<List<T>> Function(int offset, int pageSize) loadPage,
  required String Function(T item) idOf,
  int pageSize = 100,
}) async {
  if (pageSize < 1 || pageSize > 500) {
    throw ArgumentError.value(
      pageSize,
      'pageSize',
      'Must be between 1 and 500.',
    );
  }

  final itemsById = <String, T>{};
  var offset = 0;
  while (true) {
    final page = await loadPage(offset, pageSize);
    for (final item in page) {
      final id = idOf(item);
      if (id.isEmpty) {
        throw StateError('A paged server record has an empty identity.');
      }
      itemsById.putIfAbsent(id, () => item);
    }
    if (page.length < pageSize) break;
    offset += pageSize;
  }
  return itemsById.values.toList(growable: false);
}
