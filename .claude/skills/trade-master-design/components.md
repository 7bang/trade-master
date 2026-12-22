# 화면·위젯 카탈로그 (trade_master/lib 기준, 2026-12-22)

새 UI를 만들기 전에 여기서 먼저 찾는다. 새 공유 위젯이나 화면을 만들면 같은 형식으로 추가한다.
`상태: 제안`은 아직 결정하지 않은 정리 후보다. 사용자가 하기로 하면 만들고 `있음`으로 바꾼다.

## 화면 목록

| 화면 | 경로 | 들어가는 곳 | 모양 |
|---|---|---|---|
| 로그인 | `screens/auth/login_screen.dart` | `/` | 세로형 로고(150) + 이메일 로그인 |
| 회원가입 | `screens/auth/signup_screen.dart` | `/signup` | 심볼(72) + 이메일 가입 |
| 사업장 설정 | `screens/auth/business_setup_screen.dart` | `/business-setup` | 가입 직후 사업장 이름·연락처 |
| 거래처 목록 | `screens/customer/customer_list_screen.dart` | 탭 1 `/customers` | 목록 (앱바에 가로형 로고, 검색 다이얼로그) |
| 거래처 상세 | `screens/customer/customer_detail_screen.dart` + `customer_detail_sections.dart` | `/customers/:id` | 상세 (잔액, 거래 목록, 공유 메뉴, `AiVoiceFab`, 독촉 문구) |
| 거래처 추가·수정 | `screens/customer/customer_form_screen.dart` | `/customers/new`, `:id/edit` | 입력 |
| 거래 입력 (1건) | `screens/transaction/transaction_form_screen.dart` | `/customers/:id/transactions/new` | 입력 |
| 거래 입력 (여러 건) | `screens/transaction/multi_transaction_form_screen.dart` | `…/transactions/multi` | 입력 (`TransactionEntryFields` 여러 개) |
| AI 자동 입력 | `screens/ai/ai_transaction_input_screen.dart` | 거래처 상세·거래내역에서 `MaterialPageRoute` | [말·글자 입력] · [사진 입력] 탭 → `DraftResultCard` |
| 경영 인사이트 | `screens/ai/insight_screen.dart` | 거래내역 탭 앱바에서 `MaterialPageRoute` | AI 요약 카드 |
| 품목 목록 | `screens/product/product_list_screen.dart` | 탭 2 `/products` | 목록 |
| 품목 추가·수정 | `screens/product/product_form_screen.dart` | `/products/new`, `:id/edit` | 입력 (삭제는 앱바) |
| 거래내역 | `screens/transaction/transaction_list_screen.dart` | 탭 3 `/transactions` | 목록 (거래처 선택·기간 필터 다이얼로그, 50건씩) |
| 거래 상세 | `screens/transaction/transaction_detail_screen.dart` | `/transactions/:id` | 상세 (앱바 아이콘: 공유·수정·삭제) |
| 견적서·납품서 | `screens/document/trade_document_screen.dart` | 거래처 상세 공유 메뉴에서 `MaterialPageRoute` | 문서 작성 → 이미지 공유 |
| 설정 | `screens/settings/settings_screen.dart` | 탭 4 `/settings` | 계정·사업장·공지·카카오 문의·앱 정보·로그아웃 |
| 사업장 수정 | `screens/settings/business_edit_screen.dart` | `/settings/business/edit` | 입력 (앱바 ✓와 아래 버튼이 둘 다 있음 — 정리 후보) |
| 공지사항 | `screens/settings/announcements_screen.dart` | 설정에서 `MaterialPageRoute` | 목록 + 내용 다이얼로그, `ImportantAnnouncementPopup` |

## 상황별 빠른 찾기

| 상황 | 쓸 것 |
|---|---|
| 불러오는 중 | `LoadingView` |
| 불러오기 실패 + 다시 시도 | `ErrorView(error:, onRetry:)` |
| 목록이 비었을 때 | `EmptyStateView(icon:, title:, subtitle:, actionLabel:, onAction:)` |
| 당겨서 새로고침 | `RefreshIndicator(onRefresh: () => ref.pullToRefresh(xxxProvider.future))` |
| 긴 목록 끝 (다음 페이지) | `LoadMoreFooter` + `transactionPagesProvider` |
| 거래처 잔액 표시 (받을 돈/줄 돈) | `BalanceAvatar` + `Formatters.formatBalance` |
| 거래 한 건의 방향 표시 | `TransactionTypeAvatar` |
| 거래 입력 칸 (유형·날짜·품목·수량·단가·금액·메모) | `TransactionEntryFields` + `TransactionEntry` |
| 로고 | `BrandLogo.horizontal / .vertical / .symbol` |
| 완료·오류·안내 알림 | `context.showSuccess / showError / showInfo` |
| 오류 문구 | `userMessage(e)` |
| AI가 정리한 거래 초안 확인·수정 | `DraftResultCard` |
| 말로 거래 입력 | `AiVoiceFab`(거래처 상세의 FAB), `VoiceInputButton`(AI 자동 입력 화면) |
| 미수 독촉 문자 만들기 | `showCollectionMessageSheet` |
| 공유용 영수증 / 내역서 / 견적·납품서 이미지 | `TransactionReceiptWidget` / `CustomerStatementWidget` / `TradeDocumentWidget` + `ShareService().shareWidget` |
| 하단 탭 + 공지 빨간 점 + 중요 공지 팝업 | `MainNavigationShell` |
| 삭제·로그아웃 확인 | 지금은 화면마다 `AlertDialog` (아래 "제안" 참고) |

## 공통 위젯 (있음)

### LoadingView / ErrorView / EmptyStateView
- 경로: `lib/widgets/common_widgets.dart` · 상태: 있음
- `ErrorView`: 오류 아이콘(danger, 64) + "불러오지 못했습니다"(titleLarge) + `userMessage` + [다시 시도](인주 버튼).
- `EmptyStateView`: 흐린 큰 아이콘(grayLight, 80) + 제목(18, gray) + 설명(14, gray) + 행동 버튼 하나(인주).
  - 설명 글자 14px는 기준(15) 미만이다. 이 위젯 하나만 고치면 모든 빈 화면이 따라 바뀐다.
  - 행동 버튼 아이콘이 항상 `Icons.add`라서, 거래처 목록의 "검색 초기화" 버튼에도 + 가 붙는다. 고칠 때 아이콘을 인자로 받게 한다.
- 화면마다 로딩·오류·빈 상태를 직접 만들지 않는다.

### BalanceAvatar / TransactionTypeAvatar
- 경로: `lib/widgets/common_widgets.dart` · 상태: 있음
- 흰 바탕 40px 원 + 색 테두리 2px + 아이콘색(`_StatusCircle`). 받을 돈 = 황토·아래 화살표, 줄 돈 = 남색·위 화살표. `Semantics` 라벨 포함.
- 목록에서 거래처·거래 앞에 둔다. 다른 상태 원형이 필요하면 `_StatusCircle`을 같은 방식으로 재사용한다(필요하면 공개 위젯으로 바꾼다).

### LoadMoreFooter
- 경로: `lib/widgets/common_widgets.dart` · 상태: 있음
- 화면에 나타나면 다음 페이지를 불러오고, 실패하면 문구 + "다시 시도". 페이지 목록의 마지막 항목으로 넣는다.

### TransactionEntryFields / TransactionEntry
- 경로: `lib/widgets/transaction_entry_fields.dart` · 상태: 있음
- 단일 거래 입력과 다건 거래 입력이 함께 쓴다. 입력 칸 변경은 여기 한 곳에서.
- 바깥 `Form` 안에 넣고, 값이 바뀌면 `onChanged`로 다시 그린다.

### BrandLogo
- 경로: `lib/widgets/brand_logo.dart` · 상태: 있음
- 기본 높이: 가로형 36, 세로형 140, 심볼 40. 지금 쓰는 곳: 거래처 목록 앱바(가로형 36), 로그인(세로형 150), 회원가입(심볼 72), 앱 정보(심볼 48).
- 비율 변형·그림자·색 변경 금지(BRAND_GUIDE.md 2.5). 높이만 바꾼다.

### 스낵바
- 경로: `lib/utils/snackbars.dart` · 상태: 있음
- `showSuccess`(success 배경), `showError`(danger 배경, 예외를 넘기면 사용자용 문구로 변환), `showInfo`(테마 기본 = 먹남 배경).
- `ScaffoldMessenger`를 화면에서 직접 부르지 않는다.

### DraftResultCard
- 경로: `lib/widgets/ai/draft_result_card.dart` · 상태: 있음
- AI 초안의 줄 = 이름 · 값 · ✎, 줄 전체가 눌림 영역. 누르면 숫자/글자/품목 고치기 하단 시트.
- 품목 고치기 순서: 비슷한 품목 → 전체 품목 검색 → 새 품목 → 품목 없이.
- AI 결과를 보여주는 새 화면은 이 패턴(초안 → 줄 단위 수정 → 확인 후 저장)을 따른다. 글자 11–14가 3곳 있다(정리 후보).

### VoiceInputButton / AiVoiceFab
- 경로: `lib/widgets/ai/voice_input_button.dart`, `ai_voice_fab.dart` · 상태: 있음
- `AiVoiceFab`은 거래처 상세 화면의 FAB, `VoiceInputButton`은 AI 자동 입력 화면의 큰 마이크 버튼.
- 듣는 중에는 소리 크기 막대 5개(`AnimatedContainer` 120ms). 이 앱에서 거의 유일한 커스텀 애니메이션이다.
- 이어서 듣기, 다시 누르면 바로 마침, 마친 뒤 최종 문장만 전달.

### showCollectionMessageSheet
- 경로: `lib/widgets/ai/collection_message_sheet.dart` · 상태: 있음
- 하단 시트로 미수 안내 문자를 만들고 고쳐서 보낸다. 상대에게 보내는 문구는 정중하게, 서명은 사업장명(연락처).

### 공유 이미지 (영수증·내역서·견적서·납품서)
- 경로: `lib/widgets/receipts/` · 상태: 있음
- 400px 폭 흰 배경 위젯을 캡처해 이미지로 공유한다(`ShareService`, 웹은 `XFile.fromData`). 스타일은 `ReceiptStyles`만 쓴다.
- 하단 표기: 영수증·내역서 "폰거래장 온", 견적·납품서 "폰거래장 온으로 작성".
- 캡처 전 300ms 기다림이 있다(그리기 완료 대기). 바꾸지 않는다.

### MainNavigationShell
- 경로: `lib/widgets/main_navigation_shell.dart` · 상태: 있음
- 하단 탭 4개(테마의 navigationBarTheme). 안 읽은 공지가 있으면 설정 탭에 인주 점(9px). 로그인 후 안 읽은 중요 공지를 한 번 팝업으로 보여준다(`ImportantAnnouncementPopup`).

## 제안 (사용자가 결정하면 만든다)

### showConfirmDialog
- 경로: `lib/widgets/common_widgets.dart`에 함수로 추가 · 상태: 제안
- 지금 거래 삭제(transaction_detail), 거래처 삭제(customer_detail), 품목 삭제(product_form), 로그아웃(settings) 4곳이 같은 모양의 `AlertDialog`(제목 + 설명 + [취소] · [확인])를 각자 만든다.
  (거래처 검색, 거래처 선택·기간 필터, 공지 내용 다이얼로그는 확인창이 아니라서 해당 없음)
- 시그니처 예: `Future<bool> showConfirmDialog(BuildContext context, {required String title, required String message, String confirmLabel = '삭제', bool destructive = true})`
- 설명에는 무엇이 사라지고 무엇이 바뀌는지 쓴다. 버튼은 48 이상, 글자 17.
- 만들면 기존 4곳을 이것으로 바꾸고 상태를 `있음`으로.

<!-- 새 위젯·화면은 이 아래에 같은 형식으로 추가 -->
