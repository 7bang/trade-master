---
name: trade-master-design
description: 폰거래장 온(trade-master, trade_master/ Flutter 앱)의 화면, 위젯, 문구, 애니메이션을 만들거나 고치거나 디자인을 검토할 때 사용. BRAND_GUIDE.md를 코드에서 지키는 방법, OnColors·AppTheme 토큰 사용법, 기존 위젯 카탈로그, 40대 이상 시장 상인 기준 가독성 규칙, 출시 전 체크리스트를 제공한다.
---

# 폰거래장 온 디자인 스킬

폰거래장 온은 40대 이상 시장 상인·도매업체 사장님이 종이 거래장 대신 폰으로 거래를 기록하고 공유하는 앱이다.
사용자는 노안이 있고, 시장 야외 햇빛 아래에서, 장갑 낀 손이나 바쁜 손으로 폰을 쓴다.
브랜드 성격은 "믿음직한 동네 경리 실장님": 꼼꼼하고 차분하며 잘난 척하지 않는다.
그래서 디자인 목표는 **크게, 또렷하게, 틀림없이**다. 화려함이나 새로움은 목표가 아니다.

## 작업 순서 (매번)

1. 기준 문서는 루트의 `BRAND_GUIDE.md`다. 색·글자·로고·상태 표시가 걸리는 작업이면 해당 장을 먼저 읽는다. 이 스킬과 다르면 BRAND_GUIDE.md를 따르고, 이 스킬을 고친다.
2. `tokens.md`를 읽고 색은 `OnColors`, 글자는 `Theme.of(context).textTheme`, 버튼·카드·입력칸 모양은 `AppTheme` 기본값을 쓴다. `Color(0x…)`를 새로 쓰지 않는다.
3. `components.md`에서 기존 위젯을 찾아 재사용한다. 같은 역할을 새로 만들지 않는다.
4. 외부 사이트(21st.dev, beautifului.dev 등)의 React 컴포넌트를 참고하면 `porting.md`를 따른다.
5. 끝내기 전에 아래 "완료 체크리스트"를 돌린다.

## 색

- 비율은 **한지 60 : 먹남 30 : 인주 10**. 화면 배경 한지(`OnColors.paper`), 카드·시트 흰색, 글자 먹남(`OnColors.ink`).
- 인주(`OnColors.vermilion`)는 **저장·확정 버튼, 선택 상태, 심볼에만**. 장식용 아이콘, 헤더, 일반 강조에 쓰지 않는다(그건 `ink`).
- 한 화면에 인주색 큰 버튼은 하나. 나머지는 `OutlinedButton`(먹남 테두리) 또는 `TextButton`.
- 거래 방향: 받을 돈(미수) `OnColors.receivable`(황토), 줄 돈 `OnColors.payable`(남색). **빨강·초록을 돈의 방향에 쓰지 않는다.** 인주가 브랜드색이라 빨강을 오류로 읽으면 헷갈린다.
- 알림: 완료 `success`, 오류·삭제 `danger`, 안내 `info`. 삭제·오류는 반드시 아이콘이나 문구를 같이 쓴다.
- 그라데이션, 그림자(`elevation`), glow, 보라색은 쓰지 않는다. 구분은 `OnColors.line` 테두리로 한다.
- 예외: 카카오톡 버튼의 카카오 노랑(`#FAE100`, 설정 화면)처럼 다른 회사 브랜드 버튼은 그 회사 규칙을 따른다. 새 예외를 만들면 tokens.md에 적는다.

## 상태 표시

- 상태는 **색 + 기호 + 글자**를 함께 쓴다. 예: `✓ 입금완료`, `! 미수`. 색만으로 구분하지 않는다.
- 상태 원형·배지는 배경 채움 대신 **테두리 + 글자/아이콘색**(햇빛 아래에서 더 선명). `BalanceAvatar`, `TransactionTypeAvatar`가 이 방식이다.
- 받을 돈은 아래 화살표·황토, 줄 돈은 위 화살표·남색. 새 화면에서도 같은 짝을 유지한다.

## 글자

- 본문 최소 **17px**(`bodyLarge`), 보조 글자 최소 **15px**(`bodySmall`). 14px 이하는 화면 UI에 새로 쓰지 않는다.
  - 예외: 공유용 이미지(영수증·내역서·견적서, `widgets/receipts/`)는 400px 폭 이미지라 `ReceiptStyles` 값을 따른다.
- 크기는 `fontSize` 숫자 대신 `textTheme`(titleLarge 20 / titleMedium 17 / bodyLarge 17 / bodyMedium 16 / bodySmall 15)을 우선 쓴다.
- 금액은 크게(20–32px), 굵게(w800), 쉼표와 `원`. 표기는 `Formatters.formatCurrency`, 잔액은 `Formatters.formatBalance`(받을 돈/줄 돈 글자 포함).
- 세로로 비교하는 금액(목록, 합계)에는 `fontFeatures: [FontFeature.tabularFigures()]`를 넣어 자릿수를 맞춘다.
- 날짜·전화번호는 `Formatters`(formatDate, formatDateKorean, formatDateShort, formatPhoneNumber)만 쓴다.
- 앱 이름은 항상 `폰거래장 온`(띄어쓰기). "거래클립", "AI거래장인" 같은 옛 이름을 새로 쓰지 않는다.

## 레이아웃과 터치

- 주요 버튼 높이 **56px**(테마 기본), 모든 누름 영역 최소 **48×48**. `IconButton`만 있는 줄에는 `tooltip`을 단다(스크린리더 이름).
- 모서리: 카드·버튼·입력칸 14, 배지·칩 8, FAB 16. 간격은 4의 배수(8·12·16·20·24).
- 저장 같은 주요 행동은 화면 아래 엄지가 닿는 곳에 둔다. 키보드가 올라와도 저장 버튼과 입력칸이 가려지지 않게 한다.
- 거래 입력은 단일(`transaction_form_screen`)과 다건(`multi_transaction_form_screen`)이 같은 `TransactionEntryFields`를 쓴다. 입력 칸을 바꿀 때는 이 위젯 하나만 고친다.
- 이름·품목명은 1줄 말줄임, 금액이 밀려나면 안 된다. 메모는 상세 화면에서 전체를 보여준다.

## 인터랙션과 문구

- 문구는 존댓말, 짧게, 시장 상인이 쓰는 말로. 회계 용어(채권·채무·미지급금) 대신 "받을 돈·줄 돈".
- 버튼 글자는 동사로 끝낸다: "거래 입력하기", "저장", "삭제", "다시 시도".
- 되돌릴 수 없는 동작(거래·거래처·품목 삭제)과 로그아웃은 확인창을 거친다. 확인창에는 **무엇이 사라지고 무엇이 바뀌는지**("거래처 잔액이 재계산됩니다")를 쓰고, 삭제 버튼은 `OnColors.danger` 글자.
  현재는 화면마다 `AlertDialog`를 직접 만든다(거래·거래처·품목 삭제, 로그아웃 4곳). 새 코드는 components.md의 `showConfirmDialog`(예정)가 생기면 그것을 쓴다.
- 완료·오류 알림은 `context.showSuccess / showError / showInfo`(utils/snackbars.dart). 오류 문구는 `userMessage(e)`, `e.toString()`을 화면에 보이지 않는다.
- 불러오기·오류·빈 목록은 `LoadingView`, `ErrorView(onRetry)`, `EmptyStateView`(아이콘 + 제목 + 설명 + 행동 하나).
- 긴 목록은 페이지 단위로 불러오고 끝에 `LoadMoreFooter`.

## AI·음성 입력 화면

- AI가 정리한 결과는 **초안**이다. 사용자가 확인하고 고친 뒤에만 저장한다(`DraftResultCard` → "거래 입력하기").
- 초안의 각 줄은 줄 전체가 눌림 영역이고, 누르면 그 값만 고치는 하단 시트가 열린다.
- 음성 입력은 기기 음성 인식만 쓰고, 듣는 중에는 소리 크기 막대로 "듣고 있음"을 보여준다. 말하는 도중 글자를 계속 바꿔 보여주지 않는다(plan-voice-input.md).
- AI가 확신하지 못한 값(거래처·품목 불명확)은 비워 두거나 확인 필요로 표시하고, 추측한 값을 확정처럼 보여주지 않는다.

## 모션

이 앱은 매일 수십 번 거래를 적는 장부다. **기본은 애니메이션 없음.**

- 허용: Material 기본 전환(화면 이동, 시트·다이얼로그), 눌림 효과(InkWell), 음성 입력 레벨 막대(120ms).
- 새로 넣을 때: 150–250ms, `Curves.easeOutCubic`, 위치·투명도·크기 비율만(`AnimatedOpacity`, `AnimatedScale`, `AnimatedSlide`, `AnimatedSwitcher`). `Curves.easeIn`은 쓰지 않는다.
- 목록 순차 등장, 금액 카운트업, 튀는(bounce) 효과는 쓰지 않는다. 금액은 바로 정확하게 보여야 한다.
- `MediaQuery.of(context).disableAnimations`가 true면 움직임을 끈다.

## 다크 모드

BRAND_GUIDE.md 4.2에 다크 색이 정의되어 있지만, 앱은 아직 `AppTheme.lightTheme`만 쓴다(main.dart).
위젯이 `OnColors` 상수를 직접 쓰기 때문에 다크 모드는 별도 작업이다. 요청받지 않으면 다크 모드 코드를 추가하지 않는다.
다크 모드 작업을 하게 되면, 먼저 `OnColors` 직접 사용을 `Theme.of(context).colorScheme`이나 ThemeExtension으로 옮기는 것부터 한다.

## 완료 체크리스트

끝내기 전에 확인하고, 확인하지 못한 항목은 사용자에게 알린다.

- [ ] 본문 17px·보조 15px 이상인가 (영수증 이미지 제외)
- [ ] 인주색이 저장·확정·선택에만 쓰였는가, 큰 인주 버튼이 화면에 하나인가
- [ ] 받을 돈 황토 / 줄 돈 남색, 상태는 색 + 기호 + 글자인가
- [ ] 시스템 글자 크기 1.3배 이상에서 금액·버튼이 잘리거나 넘치지 않는가
- [ ] 거래처 0명, 거래 0건 (`EmptyStateView`와 행동 버튼)
- [ ] 거래 많을 때 (수백 건, 큰 금액 123,456,789원, 긴 거래처·품목명)
- [ ] 네트워크 오류 (`ErrorView` 다시 시도, `showError`)
- [ ] 삭제 등 되돌릴 수 없는 동작은 확인창을 거치는가
- [ ] 누름 영역 48 이상, 아이콘만 있는 버튼에 tooltip
- [ ] `Color(0x…)`·숫자 fontSize 하드코딩 없이 토큰·textTheme을 썼는가
- [ ] `flutter analyze`, `flutter test` 통과

## 학습된 취향

사용자가 디자인을 지적하거나 고쳐 달라고 하면, 같은 지적이 반복되지 않도록 아래에 규칙으로 한 줄씩 추가한다.
형식: `- YYYY-MM-DD: 규칙 (이유)`. 기존 규칙과 충돌하면 새 규칙을 따르고, 충돌하는 기존 줄을 고친다.
브랜드 원칙 자체(색·글자 크기·로고)가 바뀌는 지적이면 BRAND_GUIDE.md도 고칠지 사용자에게 묻는다.
추가한 뒤에는 무엇을 추가했는지 사용자에게 한 줄로 알린다.

<!-- 여기부터 추가 -->
