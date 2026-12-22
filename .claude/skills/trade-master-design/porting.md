# 외부 React 컴포넌트를 Flutter로 옮기기

사용자가 외부 디자인(21st.dev, beautifului.dev 같은 사이트, 다른 앱 화면 캡처)을 보여주며 "이런 느낌으로"라고 할 때만 이 파일을 쓴다. 평소 화면 작업은 SKILL.md와 components.md로 충분하다.
그런 사이트의 컴포넌트는 React + Tailwind다. 이 앱은 Flutter라서 그대로 쓸 수 없다.
코드를 **디자인 명세**로만 읽고, 구조와 상태의 의도만 살려 폰거래장 온의 토큰으로 다시 만든다.

## 가져오기 전에

1. **이 앱에 맞는가:** 사용자는 40대 이상 시장 상인이다. 히어로 섹션, 셰이더, 파티클, 글래스모피즘, 네온, 3D 카드, 숫자 카운트업은 가져오지 않는다.
   가져올 만한 것: 목록 행, 단계 표시, 확인 카드, 빈 상태, 하단 시트 구성, 숫자 입력 키패드 배치.
2. **이미 있는가:** `components.md`에 같은 역할이 있으면 그것을 개선한다.
3. **라이선스:** MIT면 위젯 파일 위에 `// 참고: <URL> (MIT)`. 불분명하면 코드를 옮기지 말고 시각 참고만 한다.
4. **새 패키지:** `flutter_animate` 같은 패키지가 필요하면 추가 전에 사용자에게 묻는다.

## 바꿔야 할 것

| 외부 코드 | 폰거래장 온에서 |
|---|---|
| 색 (`zinc-*`, `slate-*`, `violet-*`, hex) | `OnColors` (배경 paper, 카드 흰색, 글자 ink, 행동 vermilion) |
| 그라데이션, `shadow-*`, glow, `backdrop-blur` | 제거. 카드는 테마 기본(테두리 line, elevation 0) |
| `text-sm`(14px), `text-xs`(12px) | 최소 bodySmall 15, 본문 bodyLarge 17 |
| `h-9`, `h-10` 버튼 | 테마 기본 56 (작은 버튼도 누름 영역 48) |
| `rounded-md`, `rounded-xl` | 카드·버튼 14, 배지 8 |
| `p-4`, `gap-3` (Tailwind 1단위 = 4px) | `EdgeInsets.all(16)`, `SizedBox(height: 12)` — 4의 배수 |
| `flex flex-col` / `flex-row` / `flex-1` | `Column` / `Row` / `Expanded` |
| `truncate`, `line-clamp-2` | `maxLines: 1/2, overflow: TextOverflow.ellipsis` |
| hover 효과 | 제거. 눌림은 InkWell 기본 |
| framer-motion `animate`, `AnimatePresence` | 대부분 제거. 꼭 필요하면 `AnimatedSwitcher`·`AnimatedOpacity`, 150–250ms, easeOutCubic |
| spring·bounce | 쓰지 않음 |
| Dialog / Sheet / Toast | `showDialog`(확인), `showModalBottomSheet`(선택·수정), `context.showSuccess/showError` |
| 영어 문구 | 짧은 존댓말 한국어, "받을 돈·줄 돈" 같은 상인 말 |
| `useState` | 작은 UI 상태는 `StatefulWidget`, 공유 상태는 Riverpod provider |

## 관리자 웹(admin-web)으로 옮길 때

관리자 웹은 빌드 도구 없는 정적 HTML/JS(`admin-web/public/`)다. React·Tailwind를 들여오지 않는다.

- 구조만 HTML로 옮기고, 색·모서리는 `index.html`의 CSS 변수(`var(--ink)`, `var(--line)`, `var(--radius)` …)로 바꾼다.
- Tailwind 클래스를 쓰는 대신 기존 클래스(`.card`, `.tile`, `.table-wrap`, `.badge`, `.muted`, `.recv`/`.pay`)를 재사용하고, 없으면 `<style>`에 짧게 추가한다.
- 차트는 dataviz 스킬 규칙과 `--chart` 색을 따른다.
- DB 값·사용자 입력을 넣을 때는 반드시 `esc()`.

## 끝나고 나서

- SKILL.md 완료 체크리스트 (특히 글자 크기, 인주 사용 위치, 시스템 글자 크기 확대)
- `components.md`에 추가
- `flutter analyze`, `flutter test`

## Claude Code에 줄 때 쓰는 프롬프트

```
아래 React 컴포넌트를 trade-master-design 스킬의 porting.md 순서대로 Flutter 위젯으로 옮겨줘.
출처: <URL>
[코드 붙여넣기]
```
