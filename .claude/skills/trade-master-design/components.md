# 위젯 카탈로그 (trade_master/lib 기준)

새 UI를 만들기 전에 여기서 먼저 찾는다. 새 공유 위젯을 만들면 같은 형식으로 추가한다.
`상태: 예정`은 아직 없지만 만들기로 한 것이다. 처음 필요할 때 명세대로 만들고 `있음`으로 바꾼다.

## 상황별 빠른 찾기

| 상황 | 쓸 것 |
|---|---|
| 불러오는 중 | `LoadingView` |
| 불러오기 실패 + 다시 시도 | `ErrorView(error:, onRetry:)` |
| 목록이 비었을 때 | `EmptyStateView(icon:, title:, subtitle:, actionLabel:, onAction:)` |
| 긴 목록 끝 (다음 페이지) | `LoadMoreFooter` |
| 거래처 잔액 표시 (받을 돈/줄 돈) | `BalanceAvatar` + `Formatters.formatBalance` |
| 거래 한 건의 방향 표시 | `TransactionTypeAvatar` |
| 거래 입력 칸 (유형·날짜·품목·수량·단가·금액·메모) | `TransactionEntryFields` + `TransactionEntry` |
| 로고 | `BrandLogo.horizontal / .vertical / .symbol` |
| 완료·오류·안내 알림 | `context.showSuccess / showError / showInfo` |
| 오류 문구 | `userMessage(e)` |
| AI가 정리한 거래 초안 확인·수정 | `DraftResultCard` |
| 말로 거래 입력 버튼 | `AiVoiceFab` (목록 화면), `VoiceInputButton` (입력 화면) |
| 미수 독촉 문자 만들기 | `showCollectionMessageSheet` |
| 공유용 영수증 / 내역서 / 견적·납품서 이미지 | `TransactionReceiptWidget` / `CustomerStatementWidget` / `TradeDocumentWidget` |
| 하단 탭 + 중요 공지 팝업 | `MainNavigationShell` |
| 삭제 확인 | 현재 화면마다 `AlertDialog` → 예정 `showConfirmDialog` |

## 공통 위젯 (있음)

### LoadingView / ErrorView / EmptyStateView
- 경로: `lib/widgets/common_widgets.dart` · 상태: 있음
- `ErrorView`: 오류 아이콘(danger) + "불러오지 못했습니다"(titleLarge) + `userMessage` + [다시 시도](인주 버튼).
- `EmptyStateView`: 흐린 큰 아이콘(grayLight, 80) + 제목(18, gray) + 설명 + 행동 버튼 하나(인주, `Icons.add`).
  설명 글자가 14px라 기준(15) 미만이다. 고칠 때 이 위젯 하나만 바꾸면 모든 빈 화면이 따라 바뀐다.
- 화면마다 로딩·오류·빈 상태를 직접 만들지 않는다.

### BalanceAvatar / TransactionTypeAvatar
- 경로: `lib/widgets/common_widgets.dart` · 상태: 있음
- 배경 채움 없이 테두리 + 아이콘색 원형(`_StatusCircle`). 받을 돈 = 황토·아래 화살표, 줄 돈 = 남색·위 화살표.
- 목록에서 거래처·거래 앞에 둔다. 다른 상태 원형이 필요하면 `_StatusCircle`을 같은 방식으로 재사용한다.

### LoadMoreFooter
- 경로: `lib/widgets/common_widgets.dart` · 상태: 있음
- 화면에 나타나면 다음 페이지를 불러오고, 실패하면 문구 + "다시 시도". 페이지 목록의 마지막 항목으로 넣는다.

### TransactionEntryFields / TransactionEntry
- 경로: `lib/widgets/transaction_entry_fields.dart` · 상태: 있음
- 단일 거래 입력과 다건 거래 입력이 함께 쓴다. 입력 칸 변경은 여기 한 곳에서.
- 바깥 `Form` 안에 넣고, 값이 바뀌면 `onChanged`로 다시 그린다.

### BrandLogo
- 경로: `lib/widgets/brand_logo.dart` · 상태: 있음
- 가로형 폭 120 이상, 세로형 96 이상, 그보다 작으면 심볼. 비율 변형·그림자·색 변경 금지(BRAND_GUIDE.md 2.5).

### 스낵바
- 경로: `lib/utils/snackbars.dart` · 상태: 있음
- `showSuccess`(초록 배경), `showError`(인주 배경, 예외를 넘기면 사용자용 문구로 변환), `showInfo`(먹남 배경).
- `ScaffoldMessenger`를 화면에서 직접 부르지 않는다.

### DraftResultCard
- 경로: `lib/widgets/ai/draft_result_card.dart` · 상태: 있음
- AI 초안의 줄 = 이름 · 값 · ✎, 줄 전체가 눌림 영역. 누르면 숫자/글자/품목 고치기 하단 시트.
- 품목 고치기 순서: 비슷한 품목 → 전체 품목 검색 → 새 품목 → 품목 없이.
- AI 결과를 보여주는 새 화면은 이 패턴(초안 → 줄 단위 수정 → 확인 후 저장)을 따른다.

### VoiceInputButton / AiVoiceFab
- 경로: `lib/widgets/ai/voice_input_button.dart`, `ai_voice_fab.dart` · 상태: 있음
- 듣는 중에는 소리 크기 막대 5개(`AnimatedContainer` 120ms). 이 앱에서 거의 유일한 커스텀 애니메이션이다.
- 이어서 듣기, 다시 누르면 바로 마침, 마친 뒤 최종 문장만 전달.

### showCollectionMessageSheet
- 경로: `lib/widgets/ai/collection_message_sheet.dart` · 상태: 있음
- 하단 시트로 미수 안내 문자를 만들고 고쳐서 보낸다. 상대에게 보내는 문구는 정중하게.

### 공유 이미지 (영수증·내역서·견적서)
- 경로: `lib/widgets/receipts/` · 상태: 있음
- 400px 폭 흰 배경 위젯을 캡처해 이미지로 공유한다. 스타일은 `ReceiptStyles`만 쓴다.
- 캡처 전 300ms 기다림이 있다(그리기 완료 대기). 바꾸지 않는다.

### MainNavigationShell
- 경로: `lib/widgets/main_navigation_shell.dart` · 상태: 있음
- 하단 탭(테마의 navigationBarTheme). 로그인 후 안 읽은 중요 공지를 한 번 팝업으로 보여준다.

## 예정 (만들기로 한 것)

### showConfirmDialog
- 경로: `lib/widgets/common_widgets.dart`에 함수로 추가 · 상태: 예정
- 현재 거래 삭제(transaction_detail), 거래처 삭제(customer_detail), 품목 삭제(product_form), 로그아웃(settings) 4곳에서 같은 `AlertDialog`(제목 + 설명 + [취소] · [확인])를 반복한다.
- 시그니처 예: `Future<bool> showConfirmDialog(BuildContext context, {required String title, required String message, String confirmLabel = '삭제', bool destructive = true})`
- 설명에는 무엇이 사라지고 무엇이 바뀌는지 쓴다. 버튼은 48 이상, 글자 17.
- 만들면 기존 4곳을 이것으로 바꾸고 상태를 `있음`으로.

<!-- 새 위젯은 이 아래에 같은 형식으로 추가 -->
