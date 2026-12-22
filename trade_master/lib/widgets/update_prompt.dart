import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/on_colors.dart';
import '../services/supabase_service.dart';
import '../utils/app_version.dart';

/// 업데이트 알림 (plan-next-features.md 1장)
///
/// 앱을 열 때와 앱으로 돌아올 때 서버(app_versions)의 최신·최소 버전과 비교해 팝업을 띄운다.
/// - 최소 버전보다 낮음 → 강제: [업데이트]만, 닫을 수 없음
/// - 최신 버전보다 낮음 → 선택: [나중에] · [업데이트], 같은 버전은 하루 한 번만
/// Android에서만 동작한다. 버전 확인에 실패하면(오프라인 등) 조용히 넘어간다.
class UpdatePrompt {
  static const _snoozeKey = 'update_prompt_shown';
  static const _recheckAfter = Duration(minutes: 10);

  static bool _showing = false;
  static DateTime? _lastCheck;
  static Completer<void>? _idle;

  /// 업데이트 확인·팝업이 끝날 때까지 기다린다 (중요 공지 팝업이 겹치지 않게)
  static Future<void> get idle => _idle?.future ?? Future<void>.value();

  static bool get _supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<void> check(GlobalKey<NavigatorState> navigatorKey) async {
    if (!_supported || _showing) return;
    final now = DateTime.now();
    if (_lastCheck != null && now.difference(_lastCheck!) < _recheckAfter) return;
    _lastCheck = now;

    final idle = _idle = Completer<void>();
    try {
      final info = await SupabaseService().getAppVersionInfo();
      if (info == null) return;
      final package = await PackageInfo.fromPlatform();
      final need = decideUpdate(
        current: package.version,
        latest: info.latestVersion,
        min: info.minVersion,
      );
      if (need == UpdateNeed.none) return;

      final prefs = await SharedPreferences.getInstance();
      final today = _dateKey(now);
      final snoozeValue = '${info.latestVersion}|$today';
      if (need == UpdateNeed.optional && prefs.getString(_snoozeKey) == snoozeValue) {
        return; // 오늘 이 버전 안내는 이미 했음
      }

      if (navigatorKey.currentState?.overlay == null) return;
      if (need == UpdateNeed.optional) await prefs.setString(_snoozeKey, snoozeValue);

      final context = navigatorKey.currentState?.overlay?.context;
      if (context == null || !context.mounted) return;
      _showing = true;
      await showDialog<void>(
        context: context,
        barrierDismissible: need == UpdateNeed.optional,
        builder: (_) => _UpdateDialog(
          info: info,
          currentVersion: package.version,
          packageName: package.packageName,
          required: need == UpdateNeed.required,
        ),
      );
    } catch (_) {
      // 버전을 못 읽어도 앱 사용에는 지장 없게 넘어간다
    } finally {
      _showing = false;
      if (!idle.isCompleted) idle.complete();
    }
  }

  static String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Play 인앱 업데이트 → 안 되면 Play 스토어 앱 → 안 되면 웹 주소
  static Future<void> openUpdate(AppVersionInfo info, String packageName) async {
    try {
      final update = await InAppUpdate.checkForUpdate();
      if (update.updateAvailability == UpdateAvailability.updateAvailable &&
          update.immediateUpdateAllowed) {
        final result = await InAppUpdate.performImmediateUpdate();
        if (result != AppUpdateResult.inAppUpdateFailed) return;
      }
    } catch (_) {
      // Play 스토어에서 설치하지 않은 앱(개발용 등)이면 인앱 업데이트를 쓸 수 없다
    }
    try {
      final opened = await launchUrl(
        Uri.parse('market://details?id=$packageName'),
        mode: LaunchMode.externalApplication,
      );
      if (opened) return;
    } catch (_) {}
    await launchUrl(Uri.parse(info.storeUrl), mode: LaunchMode.externalApplication);
  }
}

class _UpdateDialog extends StatelessWidget {
  final AppVersionInfo info;
  final String currentVersion;
  final String packageName;
  final bool required;

  const _UpdateDialog({
    required this.info,
    required this.currentVersion,
    required this.packageName,
    required this.required,
  });

  String get _defaultMessage => required
      ? '지금 쓰시는 버전은 더 이상 사용할 수 없습니다.\n업데이트 후 계속 사용해주세요.\n장부 내용은 그대로 남아 있습니다.'
      : '더 편리해진 새 버전이 나왔습니다.\n지금 업데이트하시겠어요?';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return PopScope(
      canPop: !required,
      child: AlertDialog(
        icon: const Icon(Icons.system_update, size: 40, color: OnColors.ink),
        title: Text(
          required ? '업데이트가 필요합니다' : '새 버전이 나왔습니다',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              info.message ?? _defaultMessage,
              textAlign: TextAlign.center,
              style: textTheme.bodyLarge?.copyWith(height: 1.6),
            ),
            const SizedBox(height: 12),
            Text(
              '지금 버전 $currentVersion → 새 버전 ${info.latestVersion}',
              textAlign: TextAlign.center,
              style: textTheme.bodySmall,
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          if (!required)
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('나중에'),
            ),
          ElevatedButton(
            onPressed: () async {
              // 선택 업데이트는 창을 닫고, 강제는 창을 남겨 둔다 (업데이트 없이 돌아오면 그대로)
              if (!required) Navigator.of(context).pop();
              await UpdatePrompt.openUpdate(info, packageName);
            },
            child: const Text('업데이트'),
          ),
        ],
      ),
    );
  }
}
