/// 앱 버전 비교 (업데이트 알림, 공지 max_app_version)
///
/// 버전은 '1.3.0'처럼 숫자 세 개. '1.3.0+9'나 '1.3.0-beta'의 뒷부분은 무시한다.
library;

/// a < b 이면 음수, 같으면 0, a > b 이면 양수.
/// 읽을 수 없는 버전은 0.0.0으로 본다.
int compareVersions(String a, String b) {
  final pa = _parse(a);
  final pb = _parse(b);
  for (var i = 0; i < 3; i++) {
    final diff = pa[i] - pb[i];
    if (diff != 0) return diff;
  }
  return 0;
}

List<int> _parse(String version) {
  final core = version.trim().split(RegExp(r'[+\-\s]')).first;
  final parts = core.split('.');
  return List<int>.generate(
    3,
    (i) => i < parts.length ? (int.tryParse(parts[i]) ?? 0) : 0,
  );
}

/// 업데이트 안내 종류
enum UpdateNeed {
  /// 최신 버전
  none,

  /// 새 버전이 있음 — "나중에" 가능
  optional,

  /// 최소 버전보다 낮음 — 업데이트해야 쓸 수 있음
  required,
}

UpdateNeed decideUpdate({
  required String current,
  required String latest,
  required String min,
}) {
  if (compareVersions(current, min) < 0) return UpdateNeed.required;
  if (compareVersions(current, latest) < 0) return UpdateNeed.optional;
  return UpdateNeed.none;
}

/// 공지의 max_app_version: 비어 있으면 모두에게, 있으면 그 버전 **미만** 앱에만 보인다.
bool isVisibleForVersion({required String? maxAppVersion, required String current}) {
  if (maxAppVersion == null || maxAppVersion.trim().isEmpty) return true;
  return compareVersions(current, maxAppVersion) < 0;
}

/// 서버의 app_versions 한 줄
class AppVersionInfo {
  final String latestVersion;
  final String minVersion;
  final String? message;
  final String storeUrl;

  const AppVersionInfo({
    required this.latestVersion,
    required this.minVersion,
    this.message,
    required this.storeUrl,
  });

  factory AppVersionInfo.fromJson(Map<String, dynamic> json) => AppVersionInfo(
        latestVersion: json['latest_version'] as String,
        minVersion: json['min_version'] as String,
        message: json['message'] as String?,
        storeUrl: json['store_url'] as String,
      );
}
