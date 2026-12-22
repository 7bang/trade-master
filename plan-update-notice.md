# 업데이트 알림 — 작업 기록

> 작성 2026-12-22 · 브랜치 `feature/update-notice` · 상태: **구현 완료, 실기기 테스트 전**
> 결정 사항은 `plan-next-features.md` 1장. 대상 버전 1.3.0 (Android만)

## 동작
| 상황 | 앱 |
|---|---|
| 내 버전 < 최소 버전 | **강제** 팝업 "업데이트가 필요합니다" — [업데이트]만, 뒤로가기·바깥 눌러도 안 닫힘. 스토어에 갔다가 업데이트 없이 돌아와도 그대로 |
| 최소 ≤ 내 버전 < 최신 버전 | **선택** 팝업 "새 버전이 나왔습니다" — [나중에] · [업데이트]. 같은 버전은 **하루 한 번만** |
| 최신 | 아무것도 안 뜸 |
| 버전 확인 실패(오프라인 등) | 조용히 넘어감, 앱은 그대로 사용 |

- 확인 시점: 앱을 열 때, 다른 앱에 갔다가 돌아올 때(10분에 한 번까지). 로그인 전 화면에서도 동작
- [업데이트]: Play 인앱 업데이트(전체 화면) → 안 되면 Play 스토어 앱 → 안 되면 웹 주소
- 중요 공지 팝업은 업데이트 팝업이 끝난 뒤에 뜬다(겹치지 않음)
- 공지의 "이 버전 미만에게만"(`max_app_version`): 1.3.0 이상 앱이 걸러낸다. 1.2.0 이하 앱은 이 설정을 모르니 그대로 보인다

## 바뀐 곳
| 구분 | 파일 |
|---|---|
| DB | `supabase/migrations/20261222000000_app_update_notice.sql` — `app_versions`(anon도 읽기), `announcements.max_app_version`, `admin_app_versions`, `admin_save_app_version`, `admin_announcements`·`admin_save_announcement` 확장(새 인자는 기본값 있음 → 옛 관리자 웹도 동작) |
| 앱 | `lib/utils/app_version.dart`(비교·판단), `lib/widgets/update_prompt.dart`(팝업·인앱 업데이트), `main.dart`(`rootNavigatorKey`, 시작·돌아올 때 확인), `providers.dart`(`packageInfoProvider`, 공지 버전 필터), `announcement.dart`, `supabase_service.dart`(`getAppVersionInfo`), `announcements_screen.dart`(업데이트 팝업 뒤에 공지) |
| 패키지 | `in_app_update`, `shared_preferences` |
| 관리자 웹 | 상단 메뉴 **앱 버전**(최신·최소 버전, 문구, 스토어 주소), 공지 작성에 "이 버전 미만 앱에만 보이기" |
| 테스트 | `test/app_version_test.dart`, `test/announcement_test.dart` |

## 출시 순서 (꼭 이 순서로)
1. `supabase db push` — migration 먼저. 처음 값은 최신 1.2.0 / 최소 1.0.0이라 **올리기 전까지 아무 팝업도 안 뜬다**
2. 관리자 웹 배포 → "앱 버전" 메뉴가 열리는지 확인
3. `pubspec.yaml` 버전 1.3.0+9 → 앱 빌드·Play 업로드
4. Play에 **공개된 뒤** 관리자 웹 → 앱 버전 → 최신 버전 `1.3.0` 저장 (앞으로 나올 버전부터 팝업 대상)
5. 1.2.0 사용자용: 관리자 웹 → 공지 "새 버전이 나왔습니다" + 팝업 켜기 + "이 버전 미만" `1.3.0` + 링크에 스토어 주소
   - 1.2.0 앱에는 업데이트 팝업 기능이 없으므로 이 공지가 유일한 안내다

## 실기기 테스트 (Android)
- [ ] 최신 버전 = 설치 버전 → 팝업 없음
- [ ] 최신 버전을 설치보다 높게 → 선택 팝업, [나중에] 후 앱 다시 열어도 오늘은 안 뜸
- [ ] 최소 버전을 설치보다 높게 → 강제 팝업, 뒤로가기·바깥 눌러도 안 닫힘
- [ ] [업데이트] → Play 내부 테스트 트랙 설치본은 인앱 업데이트 화면, 직접 설치본(개발용)은 Play 스토어 페이지
- [ ] 비행기 모드로 시작 → 팝업 없이 정상 사용
- [ ] 중요 공지와 업데이트 팝업이 동시에 있을 때 차례로 뜸
- [ ] 공지 "이 버전 미만 1.3.0" → 1.3.0 앱에는 안 보임
- [ ] 테스트 끝나면 관리자 웹에서 최신·최소 버전을 실제 값으로 되돌리기
