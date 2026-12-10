import 'package:flutter_test/flutter_test.dart';

import 'package:notice_board/app/theme.dart';

void main() {
  test('Task 1 theme uses the brief palette', () {
    expect(primaryColor.toARGB32(), 0xFF0891B2);
    expect(tintColor.toARGB32(), 0xFFE6F6FA);
    expect(inkColor.toARGB32(), 0xFF0F2530);
    expect(errorColor.toARGB32(), 0xFFE5484D);
    expect(appSpacing.md, 16);
  });
}
