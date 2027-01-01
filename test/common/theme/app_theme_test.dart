import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_start_pack/common/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('라이트 / 다크 테마의 기본 서체는 Pretendard 이다', () {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      expect(theme.textTheme.bodyMedium?.fontFamily, 'Pretendard');
      expect(theme.primaryTextTheme.titleLarge?.fontFamily, 'Pretendard');
    }
  });

  test('Pretendard 4가지 굵기가 앱에 포함되어 있다', () async {
    final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    final pretendard = manifest.where((e) => e['family'] == 'Pretendard').toList();
    expect(pretendard, hasLength(1));

    final fonts = pretendard.single['fonts'] as List;
    expect(fonts.map((e) => e['weight']), [400, 500, 600, 700]);
    for (final font in fonts) {
      final data = await rootBundle.load(font['asset'] as String);
      expect(data.lengthInBytes, greaterThan(0));
    }
  });
}
