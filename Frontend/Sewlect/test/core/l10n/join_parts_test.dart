import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/l10n/join_parts.dart';

import '../../helpers/test_l10n.dart';

void main() {
  test('joins the parts with the translated separator', () {
    expect(testL10n.listSeparator, ' · ');
    expect(joinParts(testL10n, ['€30', 'Top', 'Cotton']), '€30 · Top · Cotton');
  });

  test('leaves out missing and empty parts', () {
    expect(joinParts(testL10n, [null, '€30', '', 'Top', null]), '€30 · Top');
  });

  test('one part stands alone, and none gives nothing', () {
    expect(joinParts(testL10n, ['Top']), 'Top');
    expect(joinParts(testL10n, [null, '']), '');
    expect(joinParts(testL10n, const []), '');
  });
}
