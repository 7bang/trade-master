# 디자인 토큰 (코드 기준)

브랜드 원본은 `BRAND_GUIDE.md` 3–5장이다. 이 파일은 그 토큰이 **코드에서 어디에 어떤 이름으로 있는지**를 정리한 것이다(2026-12-22 기준).
값을 바꿀 때는 BRAND_GUIDE.md → `on_colors.dart` / `app_theme.dart` / `admin-web/public/index.html` → 이 파일 순서로 함께 고친다.

### BRAND_GUIDE.md 5.2 예시 코드와 실제 코드의 차이
| BRAND_GUIDE 5.2 | 실제 코드 |
|---|---|
| `lib/theme/on_colors.dart` | `lib/config/on_colors.dart` |
| `OnTheme.light()` / `dark()` | `AppTheme.lightTheme` (다크 없음) |
| 다크용 `successDark` 등 | 없음. 대신 `grayLight`, `*Bg`, `receivable`/`payable`, `*OnDark` |
| ElevatedButton 글자 20 | 18 (w800) |

새 코드는 실제 코드 쪽 이름을 쓴다. 가이드 예시와 다르게 만든 이유가 생기면 이 표에 적는다.

## 1. 색: `trade_master/lib/config/on_colors.dart` (`OnColors`)

| 이름 | 값 | 쓰는 곳 |
|---|---|---|
| `ink` 먹남 | `#1F2A36` | 본문, 금액, 장식 아이콘, 헤더 |
| `paper` 한지 | `#F6F2EA` | 화면 배경, 앱바 배경 |
| `vermilion` 인주 | `#C4321E` | 주요 버튼, 선택 상태, FAB, 진행 표시 |
| `vermilionDeep` 짙은 인주 | `#A82A18` | 눌림, TextButton 글자, 작은 강조 글자 |
| `vermilionLight` 밝은 인주 | `#EF6A4A` | 어두운 배경 위 포인트 전용 |
| `gray` 장부 먹회색 | `#5A6370` | 날짜, 설명, 보조 글자, 선택 안 된 탭 |
| `grayLight` | `#9AA3AE` | 빈 화면 큰 아이콘처럼 흐린 표시 |
| `line` 장부선 | `#E2DCCF` | 구분선, 카드·입력칸 테두리, 비활성 버튼 배경 |
| `night` 밤 | `#151C24` | 어두운 배경 (현재 앱 화면에서는 거의 안 씀) |
| `success` | `#2E7D4F` | 입금완료, 저장 완료 스낵바 |
| `warning` | `#9A6212` | 미수, 확인 필요 |
| `info` | `#2F5D8A` | 공유됨, 안내 |
| `danger` (= vermilion) | `#C4321E` | 삭제·오류. 아이콘이나 문구 필수 |
| `successBg` / `warningBg` / `infoBg` / `dangerBg` | 연한 배경 | 안내 박스 배경 |
| `receivable` (= warning) / `receivableBg` | 황토 | 받을 돈(미수) |
| `payable` (= info) / `payableBg` | 남색 | 줄 돈 |
| `receivableOnDark` / `payableOnDark` | `#E0A33E` / `#7FA9D6` | 먹남 배경 위의 받을 돈·줄 돈 |

테마 안에서만 쓰는 값(`app_theme.dart`): 선택 표시 연한 인주 `#F7E3DF`(primaryContainer, 하단 탭 indicator).
허용된 예외: 카카오 노랑 `#FAE100`(settings_screen.dart의 카카오톡 버튼). 카카오·구글 로그인 버튼을 넣게 되면 각 회사의 버튼 디자인 규칙을 따르고 여기에 값을 적는다.

## 2. 테마: `trade_master/lib/config/app_theme.dart` (`AppTheme.lightTheme`)

| 요소 | 기본값 |
|---|---|
| 화면 배경 | paper |
| 앱바 | paper 배경, ink 글자, 가운데 제목 20/w800, 그림자 없음 |
| 카드 | 흰색, elevation 0, 모서리 14, `line` 테두리 |
| 입력칸 | 흰색 채움, 모서리 14, `line` 테두리, 포커스 시 `ink` 2px |
| ElevatedButton | 인주 배경, 흰 글자 18/w800, 최소 높이 56, 모서리 14, 그림자 없음 |
| OutlinedButton | 먹남 글자·테두리 17/w700, 최소 높이 56 |
| TextButton | 짙은 인주 글자 16/w700, 최소 48×48 |
| FAB | 인주, 모서리 16, 그림자 없음 |
| 하단 탭 | 흰 배경, 선택 아이콘 인주·글자 먹남 w800, 비선택 회색, 글자 14 |
| 스낵바 | 먹남 배경, 한지 글자 16, floating |
| 칩 | `line` 테두리, 모서리 8 |

위젯에서 `style:`로 이 값을 덮어쓰지 않는다. 다른 모양이 필요하면 테마에 추가하거나 사용자에게 묻는다.
지금 있는 덮어쓰기:
- 허용: 확인창의 삭제 `TextButton` 글자를 `OnColors.danger`로 (customer_detail, product_form, transaction_detail)
- 정리 후보: `business_edit_screen` 저장 버튼 padding 16, `voice_input_button` OutlinedButton

## 3. 글자 (`Theme.of(context).textTheme`)

| 토큰 | 크기 / 굵기 | 용도 |
|---|---|---|
| headlineMedium / headlineSmall | 기본 크기 / w800 | 큰 금액 헤더, 첫 화면 제목 |
| titleLarge | 20 / w700 | 화면 안 큰 제목, 오류 제목 |
| titleMedium | 17 / w600 | 카드 제목, 목록 이름 |
| bodyLarge | 17 / w400 | 본문 (최소 크기) |
| bodyMedium | 16 / w400 | 본문 보조 |
| bodySmall | 15 / gray | 날짜, 설명 (보조 최소 크기) |
| labelLarge | 17 / w700 | 버튼 |

폰트 파일은 번들하지 않았다(시스템 폰트). BRAND_GUIDE.md는 Pretendard 또는 Gothic A1을 권장하므로, 폰트를 넣는 작업은 사용자 결정 후 별도로 한다.

## 4. 모양·간격

- 모서리: 카드·버튼·입력칸 14, FAB 16, 배지·칩 8, 공유 이미지(`ReceiptStyles.borderRadius`) 8
- 간격: 4의 배수 — 8 · 12 · 16 · 20 · 24. 화면 좌우 여백 16, 빈/오류 화면 안쪽 24
- 높이: 주요 버튼 56, 누름 영역 최소 48
- 그림자: 쓰지 않음

## 5. 공유 이미지 전용: `widgets/receipts/receipt_styles.dart` (`ReceiptStyles`)

영수증·내역서·견적서는 400px 폭으로 그려서 이미지로 공유한다. 화면 UI 규칙(17px 최소) 대신 이 값을 쓴다.
제목 20, 헤더 18, 본문 14, 금액 24, 작은 글자 12, 여백 8/16/24.

## 6. 관리자 웹: `admin-web/public/index.html` `<style>`

운영자가 PC에서 보는 화면이라 글자는 표 15, 보조 13–14를 쓴다(앱 17px 규칙 예외).
CSS 변수: `--ink`, `--paper`, `--vermilion`, `--vermilion-deep`, `--gray`, `--line`, `--surface`, `--success`, `--warning`, `--info`, `--radius`(14), `--chart`(`#2B65A8`, 차트 막대 전용).
표 머리·마우스 올림 배경 `#FBF9F4`는 변수 없이 쓰고 있다(정리 후보: `--paper-soft`).
배지: `.badge`(테두리 1.5px, 모서리 8) + `.b-active`/`.b-caution`/`.b-churned`/`.b-unused`. 금액 방향: `.recv`(황토), `.pay`(남색).

## 현재 코드에서 기준을 벗어난 곳 (정리 후보)

- **보조 최소 15px보다 작은 글자:** `fontSize` 11–14가 화면 코드에 약 34곳 — transaction_detail_screen(6), customer_detail_sections(6), product_list_screen(5), customer_list_screen(3), draft_result_card(3), insight_screen(2), transaction_list_screen(2), common_widgets `EmptyStateView` 설명(14) 등. `bodySmall`(15) 이상으로 올리는 것을 검토한다. (app_theme 하단 탭 글자 14는 탭 라벨이라 유지)
- **금액 자릿수 맞춤 없음:** `FontFeature.tabularFigures()` 사용 0곳. 목록·합계 금액에 추가 검토.
- **다크 모드 미적용:** BRAND_GUIDE.md 4.2에 정의, 코드에는 lightTheme만.
- **숫자 fontSize 직접 지정이 많음:** textTheme 토큰으로 옮기면 크기 일관성을 지키기 쉽다.
- **저장 버튼 두 개:** `business_edit_screen`은 앱바 ✓와 아래 [저장]을 둘 다 둔다. 다른 입력 화면처럼 아래 버튼 하나로.
- **빈 화면 버튼 아이콘:** `EmptyStateView`가 항상 `Icons.add`를 붙여 "검색 초기화"에도 +가 보인다.

이 목록을 고칠 때는 한 번에 한 묶음씩(예: 작은 글자만) 고치고, 화면을 직접 확인한 뒤 이 목록에서 지운다.
