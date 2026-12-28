import 'package:flutter_test/flutter_test.dart';
import 'package:it_lingo/data/db_helper.dart';

void main() {
  group('shouldSeedTerms (seed_version)', () {
    test('bảng rỗng luôn cần nạp dù savedVersion bằng targetVersion', () {
      expect(
        shouldSeedTerms(
          savedVersion: 1,
          targetVersion: 1,
          existingRowCount: 0,
        ),
        isTrue,
      );
      expect(
        shouldSeedTerms(
          savedVersion: 0,
          targetVersion: 1,
          existingRowCount: 0,
        ),
        isTrue,
      );
    });

    test('cùng version và bảng đã có dữ liệu thì bỏ qua (không nạp lại từ đã xóa)',
        () {
      expect(
        shouldSeedTerms(
          savedVersion: 1,
          targetVersion: 1,
          existingRowCount: 15,
        ),
        isFalse,
      );
      expect(
        shouldSeedTerms(
          savedVersion: 3,
          targetVersion: 2,
          existingRowCount: 40,
        ),
        isFalse,
      );
    });

    test('version tăng lên thì cần nạp bổ sung', () {
      expect(
        shouldSeedTerms(
          savedVersion: 0,
          targetVersion: 1,
          existingRowCount: 15,
        ),
        isTrue,
      );
      expect(
        shouldSeedTerms(
          savedVersion: 1,
          targetVersion: 2,
          existingRowCount: 15,
        ),
        isTrue,
      );
    });
  });
}
