import 'package:flutter_test/flutter_test.dart';
import 'package:trade_clip/utils/app_version.dart';

void main() {
  group('compareVersions', () {
    test('숫자로 비교한다 (글자 순서가 아님)', () {
      expect(compareVersions('1.10.0', '1.9.0'), greaterThan(0));
      expect(compareVersions('1.2.0', '1.3.0'), lessThan(0));
      expect(compareVersions('2.0.0', '1.99.99'), greaterThan(0));
      expect(compareVersions('1.3.0', '1.3.0'), 0);
    });

    test('빌드 번호·꼬리표는 무시한다', () {
      expect(compareVersions('1.3.0+9', '1.3.0'), 0);
      expect(compareVersions('1.3.0-beta', '1.3.0'), 0);
    });

    test('자리가 모자라거나 읽을 수 없으면 0으로 본다', () {
      expect(compareVersions('1.3', '1.3.0'), 0);
      expect(compareVersions('', '0.0.0'), 0);
      expect(compareVersions('abc', '0.0.1'), lessThan(0));
    });
  });

  group('decideUpdate', () {
    test('최소 버전보다 낮으면 강제', () {
      expect(decideUpdate(current: '1.2.0', latest: '1.4.0', min: '1.3.0'), UpdateNeed.required);
    });

    test('최소 이상, 최신 미만이면 선택', () {
      expect(decideUpdate(current: '1.3.0', latest: '1.4.0', min: '1.3.0'), UpdateNeed.optional);
    });

    test('최신이면 안내 없음 (앱이 더 새로워도)', () {
      expect(decideUpdate(current: '1.4.0', latest: '1.4.0', min: '1.0.0'), UpdateNeed.none);
      expect(decideUpdate(current: '1.5.0', latest: '1.4.0', min: '1.0.0'), UpdateNeed.none);
    });
  });

  group('isVisibleForVersion', () {
    test('비어 있으면 모두에게', () {
      expect(isVisibleForVersion(maxAppVersion: null, current: '9.9.9'), isTrue);
      expect(isVisibleForVersion(maxAppVersion: ' ', current: '9.9.9'), isTrue);
    });

    test('그 버전 미만에게만', () {
      expect(isVisibleForVersion(maxAppVersion: '1.3.0', current: '1.2.0'), isTrue);
      expect(isVisibleForVersion(maxAppVersion: '1.3.0', current: '1.3.0'), isFalse);
      expect(isVisibleForVersion(maxAppVersion: '1.3.0', current: '1.4.0'), isFalse);
    });
  });

  test('AppVersionInfo.fromJson', () {
    final info = AppVersionInfo.fromJson({
      'latest_version': '1.3.0',
      'min_version': '1.0.0',
      'message': null,
      'store_url': 'https://play.google.com/store/apps/details?id=com.tradeclip.tradeclip',
    });
    expect(info.latestVersion, '1.3.0');
    expect(info.message, isNull);
  });
}
