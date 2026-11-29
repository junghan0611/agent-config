---
name: quota
description: "Codex·Claude·Antigravity(agy)·OpenCode Go 쿼터와 DeepSeek·OpenRouter API 잔액을 표시한다. OpenCode Go는 유료 모델 전체가 공유하는 5h·주간·월간 사용률과 리셋 시각을 읽는다. GLG가 다음 분신을 어느 rail로 보낼지 결정할 때 쓴다. Use when: '쿼터', '얼마 남았', '남은 크레딧', '어디로 보낼까', 'quota', 'usage', 'how much is left', 'which rail', 'rate limit check', 'OpenCode Go 쿼터', 'agy 쿼터', 'antigravity', 'gemini 쿼터'."
user_invocable: true
---

# quota — 남은 쿼터 한눈에

에이전트는 스킬 경로로, GLG는 `run.sh`로 부른다 — 같은 스크립트다.

```bash
# 에이전트 (하네스마다 baseDir이 다르므로 이쪽)
python3 {baseDir}/scripts/quota.py            # 1회 출력
python3 {baseDir}/scripts/quota.py --json     # 정규화 스냅샷

# GLG (손으로 치는 면)
./run.sh quota                 # 1회 출력
./run.sh quota:watch [초]      # TUI, 제자리 갱신 (기본 60초)
./run.sh quota:web [포트]      # http://127.0.0.1:8787 토글 (기본 8787; 떠 있으면 끔)
./run.sh quota:json            # 정규화 스냅샷
```

Codex(네이티브 CLI), Claude, agy, OpenCode Go 쿼터와 DeepSeek·OpenRouter API 잔액을 한 화면에 정렬한다. 과거 이력도, 알림도 아니다 — **지금 이 순간의 상태**만
답한다. 스크립트가 숫자를 찍으면, 에이전트가 그걸 읽어 GLG에게 산문으로 설명한다.

## 구조 — 수집 1개, 렌더러 3개

```
scripts/railauth.py   자격증명 로딩 · HTTP
scripts/collect.py    rail 조회 → 정규화 스냅샷  ← 유일한 진실
scripts/render.py     막대 · 리셋 시계 · 텍스트 레이아웃 (TUI와 웹이 공유)
scripts/quota.py      1회 / --watch(TUI) / --json
scripts/serve.py      127.0.0.1 웹 + /api/snapshot.json
```

**렌더러는 벤더를 직접 때리지 않는다.** 전부 `collect.snapshot()`을 그린다.

Grok collection, credential reads and OIDC refresh were removed on 2026-11-13. Old Grok cache entries are ignored; credential files are not deleted. Already-running TUI/web processes may retain old code and need reopening to use this change.

Web and TUI default to 60-second refreshes. Across both, at most one due rail is polled per 60 seconds, oldest attempt first. Manual one-shot output still checks eligible rails sequentially. `serve.py` caches the snapshot for its `--ttl`; independently,
`collect.py`가 **레일별 캐시**(`~/.local/share/quota/rails.json`)를 둔다. 레일 캐시는
두 가지를 한다 — `MIN_INTERVAL` 안에 다시 부르면 재폴링하지 않고, 폴링이 실패하면 마지막
성공값을 `stale`로 표시해 계속 보여준다. `collect.py --force`로 간격 가드만 건너뛸 수 있다.

rail `status`는 셋이다: `ok` / `stale`(마지막 성공값 + 실패 이유) / `unavailable`(보여줄
값이 아예 없음).

의존성 0(표준 라이브러리만). 이 스킬은 여러 하네스로 심볼릭 링크돼 펼쳐지고, 그것들은 파이썬
환경을 공유하지 않는다.

## 정규화 스냅샷

```json
{"ts": "ISO8601+09:00", "rails": [
  {"rail": "claude", "status": "ok|unavailable", "reason": null, "plan": null,
   "gauges": [{"key","label","used_pct","used","limit","unit",
               "resets_at","window","basis","active","note"}]}]}
```

각 계정 화면이 전부 같은 물건이다 — **레이블 + 퍼센트 + (선택) 사용/한도 + 리셋 시각**.
차이는 단위뿐(요청 수 / 크레딧 / 퍼센트만).

## 리셋 기준 — rail마다 다르다

"주간"이 같은 뜻이 아니다. 2026-08-25 실측:

| rail | 창 | 다음 리셋 (KST) | basis | 근거 |
|---|---|---|---|---|
| claude | 7d | 월 06:59:59 | `anchor` | 절대 시각만 옴. 5h/7d/7d-scoped 셋이 같은 경계 |
| codex-cli | plan-provided | 응답 `reset_at` | `rolling` | The response determines the primary and secondary window lengths. |
| antigravity | Gemini 5h (응답에 창 길이 없음 — 추정) | 응답 `resetTime` | `anchor` | 사용 중엔 `resetTime`이 조회 사이에 고정, 첫 사용 정확히 5h 뒤였다. 안 쓰던 Claude/GPT 버킷은 매 조회 now+창으로 밀렸다 — 첫 사용 시점 고정으로 보임 (2026-11-15 실측) |
| opencode-go | 5h · 7d · monthly | 응답 `resetsAt` | `anchor` | 5h starts with first usage, 7d resets Monday 09:00 KST, and monthly resets with the paid period. The endpoint supplies no monthly start, so monthly pacing is omitted. |
`basis`는 **엔드포인트가 실제로 알려준 것만** 기록한다. 절대 시각 하나만 오는 rail을
"롤링"이라 단정하지 않는다(`anchor`). 그래서 화면은 항상 요일과 남은 시간을 같이 찍는다 —
"7일 남음"만으로는 어느 요일에 벽이 오는지 알 수 없다.

## 배속 — 절대 퍼센트로 색칠하지 않는다

`period_start` + `resets_at`로 **기간 경과율**을 구하고, `배속 = 사용률 ÷ 경과율`을 쓴다.
같은 숫자가 정반대 뜻이 되기 때문이다 (2026-08-25 실측):

| rail | 창 | 경과 | 사용 | 배속 | 읽기 |
|---|---|---|---|---|---|
| codex-cli | 7d | 17% | 49% | **2.9배** | 하루 만에 사흘치를 태움 |
| claude | 7d Fable | 18% | 28% | 1.5배 | 약간 앞섬 |

- 막대의 `┃`(웹은 파란 세로선)가 **기간 경과 지점**. 채움이 마커를 넘어가면 앞당겨 쓴 것.
- 화면 문구는 전부 영어다(레이블·요일·카운트다운). 이 문서만 한국어다.
- 색: 배속 ≥2.0 빨강, ≥1.3 또는 절대 80% 이상 노랑, 그 외 초록. 절대 90% 이상은 무조건 빨강
  (벽 앞에서는 "페이스대로"가 위안이 안 된다).
- 경과율 5% 미만이면 비율이 요동치므로 배속을 안 찍고 절대치로 판정한다.

`period_start`는 벤더가 주면 그대로, 없으면
`resets_at - window_seconds`로 유도한다.

## 일부러 안 찍는 것

라우팅 판단에 쓰이지 않는 게이지는 뺐다 — 화면은 훑어보는 물건이지 감사 로그가 아니다.

- **codex 추가 크레딧**: 잔액 0이고 살 계획이 없다. `collect.py`에서 게이지를 만들지 않는다.

## 화면이 지키는 것

- **요일**: rail마다 리셋 요일이 달라 요일 없이는 파악이 안 된다
- **남은 시간**: `5일 17시간 뒤`
- **`active` 표시(●)**: 지금 실제로 물리고 있는 창. claude `is_active`, codex primary 등
- **배속과 경과 마커**: 위 절 참조. 절대 퍼센트만으로는 판단이 뒤집힌다

## rail별 요약

| rail | 무엇을 재나 | 엔드포인트 |
|---|---|---|
| codex-cli | Codex subscription — primary and secondary window usage from the response | `GET chatgpt.com/backend-api/wham/usage` |
| deepseek | Remaining balance per currency | `GET api.deepseek.com/user/balance` |
| openrouter | Remaining account credits (`total_credits − total_usage`), not a key spending cap | `GET openrouter.ai/api/v1/credits` |
| claude | Claude Code 구독 — `limits[]` (5h 세션 · 7d 전체 · 7d 모델별) | `GET api.anthropic.com/api/oauth/usage` |
| antigravity | AGY Gemini quota — lowest `remainingFraction` across Gemini model buckets | `POST daily-cloudcode-pa.googleapis.com/v1internal:` `loadCodeAssist` (plan from `paidTier.name`) · `retrieveUserQuota` |
| opencode-go | Go subscription — shared 5h, weekly and monthly used percentages and reset times | [GET opencode.ai/inference/go/v1/usage](https://dev.opencode.ai/docs/console/go/#usage) |

## 자격증명

토큰은 파일에서 읽어 요청 헤더로 바로 흘려보내고 절대 출력/로그하지 않는다.

- `${CODEX_HOME:-~/.codex}/auth.json` — Native Codex CLI ChatGPT login for the `codex-cli` quota rail.
- API wallets read `DEEPSEEK_API_KEY` / `OPENROUTER_API_KEY` from the process environment or simple literal assignments in `~/.env.local` (not sourced). Balance reads make no inference requests and are cached for five minutes.
- OpenCode Go reads `OPENCODE_API_KEY` from the same sources. Use a Go-enabled key. The read-only usage request uses a tool-specific User-Agent, rejects redirects, and uses a three-minute cache.
- `~/.claude/.credentials.json` — `claudeAiOauth.accessToken`
- `~/.gemini/antigravity-cli/antigravity-oauth-token` — `token.access_token`. **직접 OAuth refresh는 하지 않고, 만료(`expiry <= now`) 시에만 `agy models`를 1회 실행해 agy가 스스로 갱신하게 한 뒤 다시 읽는다.** 여전히 만료면 `stale`(캐시 6시간 안) 또는 `UNAVAILABLE — agy token expired — open agy once to refresh it`. 토큰 파일 구조를 볼 때 값을 출력하지 말 것 — 키 이름과 길이만.

## 취약점 — 정직하게

OpenCode Go와 API 잔액은 공개 엔드포인트를 쓴다. Claude·Codex·Antigravity 쿼터는 각 CLI/앱의 내부 엔드포인트를 사용한다. 실패는 개별 rail 단위로 격리된다:
한 엔드포인트가 죽어도 `UNAVAILABLE — <이유>`만 찍고 나머지는 계속 진행한다.

- **claude**: `api/oauth/usage` — **가장 예민하다.** 2026-08-25 실측: 응답
  `HTTP 429` + `Retry-After: 165` + `{"type":"rate_limit_error"}`. **이건 쿼터 소진이
  아니라 엔드포인트 rate limit이다** — 화면 문구도 `rate-limited by the endpoint —
  retry in <n>s`로 그렇게 말한다. `User-Agent: claude-code/<ver>` 헤더가 없으면 더
  빡빡한 버킷으로 떨어진다는 커뮤니티 보고도 있다.

  그래서 폴링을 3중으로 막는다:
  1. `collect.py`의 `MIN_INTERVAL["claude"] = 180`초 — 그 안에 다시 부르면 아예 안 때리고
     캐시를 준다(측정된 Retry-After 165초보다 넉넉하게)
  2. `--watch`와 웹을 합쳐 60초에 한 번, 조회 시각이 된 rail 하나만 요청한다. Claude는 위 180초 간격을 함께 적용한다.
  3. 그래도 429가 나면 `~/.local/share/quota/rails.json`의 **마지막 성공값을 `stale`로
     표시해 계속 보여준다** — 4분 지난 18%가 빈칸보다 낫다 (6시간 넘으면 버린다)
  응답의 `limits[]`가 정본이다 — `five_hour`/`seven_day`보다 넓고(모델별 scoped 창),
  `is_active`로 지금 물리는 창을 알려준다. 둘 다 없는 옛 응답용 폴백이 collect.py에 있다.
- **codex** uses the native CLI's `wham/usage` endpoint. Plan labels and primary/secondary window lengths depend on the response.
- **antigravity**: agy 바이너리가 `quota_manager` / `Cache(retrieveUserQuotaSummary)`로 때리는
  Cloud Code 내부 API(`daily-cloudcode-pa`, agy 로그에서 발견, 2026-11-15). 읽기 전용 2회 POST,
  `MIN_INTERVAL` 180초. agy로는 Gemini만 쓴다(GLG, 2026-11-15) — `retrieveUserQuotaSummary`가
  주는 Claude/GPT 그룹 weekly·5h는 일부러 안 찍고 호출도 안 한다. Gemini는 그룹 요약이 없어
  `gemini-*` 버킷 중 최소 `remainingFraction`을 한 게이지로 묶는다(실측상 전부 같은 값). 창
  길이는 응답에 없고 5h는 위 리셋 표의 관측에서 추정한 값이다. 요금제 표시는 응답의 `paidTier`를 따른다.

검증 원본(실제 응답 예시, 발견 경위, 채택하지 않기로 한 오픈소스 대안 비교)은
`~/repos/gh/agent-config/.agent-reports/quota-checks-20260820.md`.

## 2단계 — 이력과 귀속 (아직 안 만듦)

1단계는 **계정 총합의 현재 상태**만 답한다. 다음 두 층은 별개다:

- **이력**: 스냅샷을 `~/.local/share/quota/quota.db`(sqlite)에 append. 스키마가 이미
  시계열이라 스파크라인·소진 속도·"이 속도면 언제 벽" 예측이 따라온다.
  seam은 이미 있다 — `serve.py`가 갱신할 때마다 `~/.local/share/quota/last.json`을 쓴다.
- **귀속(누가 얼마나 썼나)**: **이 엔드포인트들로는 원리적으로 안 나온다.** 계정 총합만
  준다. 귀속은 하네스 로그(Claude Code JSONL, codex 로그, pi 세션)에서 따로 와야 하고,
  시간축으로 조인하는 별개 테이블이다. 섞으면 1단계가 무너진다.
