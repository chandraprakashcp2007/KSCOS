import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/shared/repositories/server_page_loader.dart';

void main() {
  test(
    'loads through an exact full-page boundary and deduplicates IDs',
    () async {
      final offsets = <int>[];
      final result = await fetchAllServerPages<String>(
        pageSize: 2,
        idOf: (item) => item,
        loadPage: (offset, limit) async {
          offsets.add(offset);
          return switch (offset) {
            0 => ['a', 'b'],
            2 => ['b', 'c'],
            _ => const [],
          };
        },
      );

      expect(offsets, [0, 2, 4]);
      expect(result, ['a', 'b', 'c']);
    },
  );

  test('stops after a short page and rejects invalid page sizes', () async {
    var calls = 0;
    final result = await fetchAllServerPages<int>(
      pageSize: 3,
      idOf: (item) => '$item',
      loadPage: (offset, limit) async {
        calls++;
        return [1, 2];
      },
    );

    expect(result, [1, 2]);
    expect(calls, 1);
    await expectLater(
      fetchAllServerPages<int>(
        pageSize: 0,
        idOf: (item) => '$item',
        loadPage: (_, _) async => const [],
      ),
      throwsArgumentError,
    );
  });
}
