# Changelog

> Versioning note: as of `v2026.6.1` this repo tracks **OpenClaw-style CalVer**
> date tags (`vYYYY.M.D`). The older `## 0.x` sections below are kept verbatim as
> history — they tracked the pinned `pi-shell-acp` consumer version, not this
> repo's own releases — and are not rewritten.

## Unreleased

## v2026.12.31-recall.1 — 하네스 작업판과 같은 대화의 원문 회상

- README에 에이전트가 어디서 돌고 어떻게 연결되는지 보여주는 [하네스 아키텍처 그림](docs/diagrams/agent-config-map.svg)을 넣었다. 공용 스킬, Pi 일반 확장과 pi-durable 네이티브 모듈, Herdr·tmux의 터미널 접속과 Entwurf의 메시지 경로를 나눴다. Oracle OpenClaw 운영, Cloudflare Pi Durable 과거 실험, Roam 후보를 별도로 표시했다. 그림은 정적이며 실시간 상태나 원격 배달을 새로 연결하지 않았다.
- pi-durable의 기본 네이티브 모듈에 [`durable_recall`](pi-durable/RECALL-TRIAL.md)을 추가했다. 압축 요약에서 빠진 세부사항을 같은 대화의 이전 원문에서 찾고 근거 항목을 다시 읽는다. Andenken 색인이나 다른 세션의 저장소는 쓰지 않는다. 합성 압축·재개와 터미널 도구 노출을 검증했고, 실제 작업에서도 원문으로 돌아가 미확정 사실과 결정된 조치를 구분했다는 보고를 받았다. 검색을 지시하지 않아도 스스로 호출하는지에 대한 대조 검수는 남았다. 실행 중인 세션에는 자동 적용되지 않는다.
- [Pi Roam](ROAM.md)의 격리 실험 계획과 [OpenRig Studio](OPENRIG.md)의 관측을 기록했다. 거처별로 출처와 관측 시각을 보여주는 현황판은 제안 단계다. Roam 설치·설정·실행은 하지 않았다.

## v2026.12.31 — 공용 M365 쓰기 경로와 Herdr 에이전트 이동

- `m365` 스킬이 조회뿐 아니라 요청받은 쓰기까지 안내한다. 메일 초안·발송·휴지통 이동, 공유 사서함, 일정, Teams, 파일, Excel, To Do, Planner의 대상 찾기와 쓰기 명령을 한 표에 모았다. 초안과 발송을 나누고, 즉시 발송·영구 삭제·새 채팅 생성처럼 되돌리기 어려운 동작은 해당 행에 적었다. 쓰기는 To Do만 실사용으로 확인했고, 나머지 경로는 문서로 정리한 단계다. EML/MSG 오프라인 검사와 프로젝트 `reference` 인입은 유지했다.
- `./run.sh setup --profile work`가 네이티브 Codex에도 `m365` 스킬만 링크한다. 이미 있는 항목은 바꾸지 않는다. 하네스에 내장된 Microsoft 커넥터를 끄는 Claude Code·Codex 설정 후보와 검수·되돌리기 절차를 추가했다. 설치는 이 후보를 자동으로 적용하지 않는다. Codex 후보가 계정에 설치된 원격 플러그인까지 막는지는 확인하지 못했다.
- Herdr App에서 `Alt+Shift+Up`과 `Alt+Home`이 첫 번째 에이전트로 이동한다. `Alt+Left/Right`는 창 이동 대신 에이전트 목록의 이전·다음 이동으로 바뀌었다. 창 이동은 `Alt+h/j/k/l`을 쓴다. 기존 사용자는 `./run.sh setup:herdr-app`으로 키를 다시 복사해야 한다.
- 어젠다 도장의 일반 호출을 `agenda-stamp-shared.sh`로 모았다. 어젠다 파일이 여러 개인 기기에서도 공용 파일을 고르고, 원본 쓰기 도구는 대상이 모호하면 멈춘다. 쓰기 보호와 대상 선택의 회귀 테스트를 추가했다.
- Oracle에서 M365 로그인과 제한된 읽기를 확인한 기록, Herdr와 Orca의 원격 작업 공간 관측을 추가했다. 세션 기억 갱신에서 자정 이후에도 이어진 대화가 통째로 빠지는 문제는 원인만 확인했고, 수선은 `NEXT.md`에 남겼다.

## v2026.12.28 — M365 공용 CLI와 작업 시간축 수선

- 브라우저 세션 캡처 기반 `m365-web` 스킬을 관리자 승인 Entra 앱을 사용하는 PnP `m365` 작업 스킬로 교체했다. Cyborg 일반 셸에서 Outlook·Teams·SharePoint·Excel·To Do 읽기와 선택한 메일의 Graph MIME 내보내기를 확인했다. EML/MSG 오프라인 검사, 첨부 회수, 프로젝트 `reference` 인입은 유지했다. Oracle 기기별 로그인과 두 하네스의 업무 조회 검수는 별도다.
- 타임라인의 Git 탐색이 묶음 폴더 아래 작업 리포를 놓치던 문제를 고쳤다. 회사 작업은 주간 총계에 포함하고, 개별 리포 상세는 공개 내보내기 대상에서 제외한다.
- `gh`가 대상 리포 소유자로 계정을 고르고, 계정을 확정할 수 없으면 쓰기 전에 멈추도록 했다. GitHub App 설치 토큰은 앱 자체의 권한으로 처리한다.
- Claude Code 서버 설정에서 세 백그라운드 명령의 차단을 제거했다. 기존 라이브 설정을 자동으로 바꾸지는 않는다. pi-durable 테스트 드라이버는 제거된 SDK 조회 API 대신 관찰 API를 쓰도록 맞췄고 운영 모듈은 그대로 뒀다.
- `bibcli` 검색 안내와 단독 배포 경로를 추가했다. 로컬 세션·가든 후보 검수와 durable 증분 편입의 후속 조건은 `NEXT.md`에 남겼다.

## v2026.12.21 — API 키 없는 구독 이미지 생성

- `glg-image`를 ChatGPT 로그인 기반 Codex 내장 `image_gen` 전용으로 바꿨다. Gemini REST 스크립트와 Pi 이미지 생성 확장을 제거했다. API 키나 유료 폴백 없이 합성 프롬프트로 PNG 저장을 확인했다. 최종 이름은 실제 파일 형식과 `__brand_codex`를 유지한다.
- OpenCode Go에서 이미지 판독과 파일 생성을 분리했다. 공개 모델 카탈로그에서 이미지 입력은 확인했지만 이미지 출력은 확인하지 못했다. 구독 한도를 넘어 종량제로 넘어가는 `Use balance` 설정도 모델 안내에 명시했다.
- `./run.sh setup:build denotecli`로 Denote CLI만 테스트·빌드·설치할 수 있게 했다. 다른 바이너리와 빌드 출처 기록은 유지한다.

## v2026.12.19 — 어젠다 동시 쓰기 보호와 공방 도구 정비

- 어젠다 도장에 대기 없는 로컬 쓰기 잠금을 추가했다. 같은 잠금을 쓰는 호출이 겹치면 후속 호출은 `agenda-busy`(75)로 종료한다. 자동 재시도나 쓰기 중단 시 원자적 복구는 제공하지 않는다.
- 릴리즈 준비 때 README의 시작 명령·지원 범위·링크·목록을 확인하도록 했다. GitHub 이슈와 댓글의 작성자 표기에는 게시 에이전트 자신의 가든 ID만 기록한다.
- `draw` 로컬 이미지 주석 스킬과 장비 사진 지도 작성 예제를 추가했다. Herdr App의 코디 알림과 tmux 작업면을 분리하는 흐름을 문서화하고 키 동작을 정리했다.
- Hermes와 OpenClaw의 집별 기억·스킬·깨움 경계를 워크벤치와 대시보드에 기록했다. 운영 설정 변경은 포함하지 않는다.
- Denote ID 충돌 방지와 Emacs 서명 API를 스킬에 반영했다. 모델·쿼터 목록을 맞추고 M365 웹 메일 인수 절차를 추가했다.

## v2026.12.11 — Herdr App 키 설정과 선택형 tmux prefix

- Herdr App의 공통 키 설정을 `herdr/app/`으로 모았다. `./run.sh setup:herdr-app`은 기존 키를 백업하고 prefix 없는 설정을 복사한다. `--prefix`를 붙이면 제공된 `Ctrl+B` 모드를 추가하며, tmux의 `Alt+C`는 그대로 쓴다. 모드 원본과 라이선스만 재사용하고 생성된 에디터 파일은 배포하지 않는다.
- Herdr App을 머신 전환에, tmux를 실제 세션·창·분할에 쓰는 구성을 문서화했다. NixOS 앱 설치·실행과 설정 복사를 분리했고, 기존 Herdr TUI 설정 스냅샷은 `herdr/tui/`로 옮겼다.
- 생성된 JSON 스냅샷에서 검증된 심볼만 클론 로컬의 경로·값 조합으로 예외 처리한다. 다른 값, 파일, 실제 자격증명은 계속 검사한다.

## v2026.12.7 — Cyborg 기억 갱신과 DB-only 배포

- `memory-sync`를 Cyborg의 로컬 BGE-M3 갱신 절차로 다시 잡았다. 단일 세션 아카이브에서 최근 90일을 계획하고, 전체 가든과 별도 색인한 뒤 실제 검색을 검사한다. OpenClaw·유료 재임베딩·자동 warm은 이 루틴에 넣지 않았다.
- 세션·가든 DB와 대응 매니페스트만 전달하는 설치 도구를 추가했다. 전송 해시, 설치 전후 읽기 검수, 실패 시 복구를 분리한다. Oracle 격리본에서 DB-only 양축 검증과 외부 질의 없는 최근 세션 조회를 확인했다. OpenRouter 의미 검색은 Andenken `v2026.12.7`의 별도 호환 승인과 승인된 공개 질의가 필요하다. Oracle 기본 경로 전환과 상시 자연어 검색은 이 검증의 범위가 아니다.
- `system-diagram` 스킬을 추가했다. 질문·카드·관계를 좌표 없이 적고, 로컬에서 `[내 담당]`, `★ 핵심`, `모름`과 관계의 근거 상태가 드러나는 SVG를 만든다.
- 전역 훅의 API 리비전 오탐을 좁게 처리했다. 출처 필드의 Git 리비전과 검증된 클론 로컬 핀만 해당하며, 동일한 값이 자격증명 필드에 쓰이면 계속 차단한다.
- Forge 스킬 심볼릭 링크를 제거하고, Monova는 원본이나 내부 경로를 배포하지 않는 `full` 전용 로컬 링크로 추가했다.

## v2026.12.2 — Claude 키바인딩 분리와 모델 호출 기준 갱신

* Claude Code 키바인딩은 리포 정본에서 로컬 일반 파일로 복사한다. 기존 심볼릭 링크는 내용을 보존해 전환하고, 이후 설치에서는 로컬 단축키를 덮어쓰지 않는다.
* Opus·Sonnet의 기본 호출 경로를 네이티브 Claude Code로 바꾸고, AGY ACP 릴리즈 점검 모델을 Gemini 4 Hydrogen으로 교체했다.
* `m365-web` 스킬의 CLI 버전과 세션 확인 절차를 갱신했다.

## v2026.11.29 — OMP 지원 종료와 OpenCode Go 사용량

### 지원 종료

* **OMP 설치 배선과 전용 설정·에이전트 프로필을 제거했다.** Entwurf의 OMP 지원 종료 결정에 맞췄다. 기존 기록의 읽기 호환과 연구 이력은 남겼으며, 이전 설치의 홈 설정·링크·세션은 자동 정리하지 않는다.

### 문서와 모델 사용

* **`AGENTS.md`를 짧은 작업 진입점으로 줄이고 `README.md`의 중복 설명을 덜었다.** 리포 소유권, 협업·비용·공개 검수·Git 경계를 앞에 두고, 운영 상세는 기존 문서와 스킬에서 찾도록 연결했다.
* **`MODELS.md`에 OpenCode Go의 Pi 실행 별칭과 추론 설정을 추가했다.** Fable은 네이티브 Claude Code의 `fable` 별칭으로 선택하고, AGY ACP의 릴리즈 점검에는 Gemini 3.8 Flash를 사용한다.
* **`quota`에 OpenCode Go를 연결했다.** 공식 사용량 API의 공유 5시간·주간·월간 사용률과 리셋을 텍스트, JSON, TUI, 웹에 표시한다. OpenCode Go 사용량 요청은 리다이렉트를 거부하며, 월간 게이지는 사용률과 리셋을 표시한다. Antigravity 쿼터도 계속 조회한다.
* **Claude Code에 모델별 effort와 compaction window 참조값을 추가하고, Codex의 모델·터미널 참조 설정을 갱신했다.**

### 기억 도구와 평가

* **`semantic-memory`가 process-only 환경 경계를 지키도록 고쳤다.** 해당 모드에서 홈 환경 파일로 되돌아가지 않는다.
* **합성 코퍼스에서 Pi 세션 검색의 도구 연결과 응답에 대한 영향을 재현할 평가 실행기와 오프라인 테스트를 보존했다.** 제한된 합성 과제에서 검색 사용 유무의 차이를 확인했다. 실제 검색 주제와 순위 개선 효과는 이후 평가에 남겼다.

## v2026.11.26 — BGE-M3 후보 세대와 검색 경로 검수

### 기억축

* **Cyborg에서 기존 운영 인덱스를 덮어쓰지 않고 BGE-M3/1024 후보를 만들었다.** 최근 90일 세션은 63,092행(JSONL 62,986 + closed durable 106), 36분 52초, LanceDB 디스크 사용량 약 344 MB, 임베딩 재시도 0이었다. 행 수·고유 ID·두 매니페스트가 일치했고 FTS를 구축했다. 가든은 15,289행, 12분 54초, DB 약 126 MB였고 중복·고아가 없었다. 세션과 가든 임베딩 모두 로컬 Ollama를 사용했다.
* **두 후보를 새 공통 경로에 조립하고 실제 CLI에서 미리 정한 검색 6건을 확인했다.** 세션 JSONL·durable 희귀어 각 1건과 가든 4건에서 기대 결과가 1위였다. 별도 빌드의 Pi는 두 축을 로드했다. 세션의 첫 주제 질의는 예상 파일이 top5에 0/4였고, Pi 도구 호출과 기본 경로 전환은 이 컷에 포함하지 않았다.
* **Oracle에서 이미 생성한 OpenRouter BGE-M3 벡터를 Cyborg에 수확했다.** 10,619행 중 상투 문구 7행을 제외한 10,612행을 재임베딩 없이 51초에 가져와 전체 FTS를 구축했다(DB 약 62 MB). 원본 freshness는 미관측이었다. 단일 토큰 시험에서 예상 청크는 교차 의미 검색과 FTS 각각 top5 0/6이었다. 호환성 승인을 발급하지 않았고 운영 전환·옛 DB 삭제·정본 아카이브 게시도 하지 않았다.
* **`memory-sync`와 `semantic-memory`를 새 세대 기준으로 정리했다.** 세션 첫 범위를 최신 90일로 고정하고 별도 후보·현행 프로필·검수 경계를 안내한다. OpenClaw 질의는 검증 전 이용 불가이며, 유료 fallback을 두지 않는다. 이전 모델·DB는 현행 경로가 아니라 복구의 이력으로 남겼다.

### 스킬·운영

* **M365 웹 세션 읽기 스킬과 Teams 업무 브리핑을 추가했다.** 읽기 절차와 쓰기 승인 경계를 문서화했다. Codex 쿼터의 계정 구분, Antigravity 토큰 갱신, 자동 조회 간격과 DeepSeek·OpenRouter 잔액 표시를 정리했다.
* **BibTeX 작업함 경로를 분리했다.** 명시적으로 작업함을 요청하면 `work.bib`로 바로 보내며, 호스트와 게이트웨이 경로를 구분했다. 일반 URL의 Zotero 경로는 유지했다.
* **Claude Code의 기본 effort를 medium으로 맞추고 Peon Ping은 가드가 있는 완료·권한 신호만 남겼다.** Pi의 ACP 압축 예산 덮어쓰기를 제거했다. Git 훅은 위임된 pre-push의 ref 입력을 보존하고 OpenClaw 세션 키 검사 픽스처를 갱신했다. 커밋 뒤 Google Chat 알림은 제거했다.

## v2026.11.20 — 설치 프로필: entwurf 사용자에게는 core, GLG에게는 full

### 기본 설치가 core가 됐다 (#34)

* **`./run.sh setup`의 기본값을 `--profile core`로 바꿨다.** `skill-tiers.tsv`가 core로 표시한 스킬만 Pi(`~/.pi/agent/skills/pi-skills/`), Entwurf Claude plugin, Claude Code(`~/.claude/skills/`)에 개별 링크한다. clone·build·설정 병합·확장·hooks·네트워크는 건드리지 않는다. 처음 오는 entwurf 사용자가 안전한 쪽으로 가고, 사정을 아는 GLG 기기가 `--profile full`을 명시한다. full은 이전 setup을 그대로 실행한다.
* **`--profile work`는 core에 회사 도구 스킬(jiracli, slack-latest, plane)을, `--with net,memory`는 웹 검색 키·andenken 기억 스킬을 더한다.** 서버 overlay(`is_server_device`)와는 독립된 축이다.
* **core는 쓰기 전에 검증하고 계획한다.** Manifest 형식·tier·이름·중복·tracked 집합 일치를 먼저 확인하고, 링크 계획 전체를 세운 뒤에 쓴다. 기존 항목은 바꾸지 않고, symlink인 중간 부모를 따라 쓰지 않으며, 보존한 항목이 있으면 `DONE (partial)`로 알린다. 새 clone에서 형제 리포로 가는 full 티어 링크(sorge, forge)가 끊긴 것은 허용한다.
* **full의 self-refresh 재시작이 받은 인자를 그대로 넘긴다.** 기본값이 core가 된 뒤 `--profile full`이 재시작에서 빠지면 전체 설치가 조용히 축소될 수 있었다. GLG 쪽 문서·스킬·확장 안내의 `./run.sh setup`·`setup:links`도 `--profile full`로 갱신했다.
* **commit, tag-release, command-recall을 core에 실었다.** agenda·기억 검색·day-axis CLI가 없으면 해당 단계를 건너뛴다. GLG 환경의 절차 본문은 바꾸지 않았다. browser-tools, medium-extractor, ghcli는 full에 남겼다.
* **독립 수용 테스트 `tests/test-setup-profiles.py`(15건)를 구현과 다른 형제가 계약만 보고 작성했다.** 합성 HOME과 합성 repo에서 네트워크 없이 실행한다. 원자적 실패, manifest 결함, 정확한 링크 집합, 보호 파일 불변, 기존 링크·중간 부모 보존, 멱등성, full dispatch를 검사한다. full 실제 설치와 git 없는 환경의 untracked 스킬 구분은 범위 밖이다.

### 문서·설정 정리

* **현행 문서에서 OpenCode 언급을 걷어냈다.** README, AGENTS, harness-surfaces, agent-config 스킬이 대상이다. 연구 기록과 이전 CHANGELOG는 보존했다.
* **`MODELS.md`의 Sol·Astra를 Pi 카탈로그에 실재하는 `gpt-6.2-sol`·`gpt-6.2-astra`로 갱신했다.**
* **일반 Pi에서 Code Mode를 전역으로 켰다(#33).** 참조 설정 `pi/settings.json`에 `defaultTools: ["+codemode"]`를 넣었다. Pi의 도구 설명에는 Web API(`TextEncoder` 등)가 없다는 말이 빠져 첫 스크립트가 실패한 일이 있었다. 그래서 QuickJS 실측 전역 목록을 live `APPEND_SYSTEM.md`에 두었다. pi-durable 적용은 entwurf#155에 다음 묶음 후보로 보류했다.
* **개인·회사 이메일 하드코딩을 스킬·명령·ENV-SETUP·테스트 픽스처에서 뺐다.** gog는 `GOG_ACCOUNT` 기본값, jira는 설정된 login을 쓴다. harness-surfaces의 pi-durable 행은 Entwurf 0.55.1과 Pi 1.5.2 SDK 10종으로 갱신했다.
* **이전 태그 뒤의 NEXT 기록 커밋(`687a06e`, `5ba5806`, `22f1896`)은 기억축 운영 레인의 좌표 갱신이다.** NEXT.md는 이 컷에서 줄이지 않았다.

### 이번 컷의 확인

* 수용 테스트 15건, 기존 run.sh·Pi package 테스트 4종, timeline 테스트, `bash -n`, `git diff --check`가 모두 통과했다. 이메일 패턴 잔존 0건(CHANGELOG 제외)을 확인했다. 새 `git clone`·`git archive` 사본에서 core 설치 rc0을 측정했다. 실제 HOME에서의 core 설치와 full 재실행은 하지 않았다.

## v2026.11.16 — 과거 기억의 새 후보와 적용 전 경계

### 과거를 다시 읽은 후보, 아직 바꾸지 않은 실사용

* **노트북에서 과거 세션을 현재 파서로 재추출한 별도 후보를 만들고 기본 검수를 마쳤다.** Andenken `71e77ca` 소스로 3,306개 JSONL 파일과 이미 승인된 closed durable 스냅샷 1건을 처리했다. 단일 fresh 실행은 12:02→15:17, build·measure 모두 exit0이었다. 133,711 unique/4096d(JSONL133,608 + durable103), manifest 쌍 일치와 S0 hits0을 실행 원문·measure JSON으로 인수했다. 후보 전체 allocated는 약2.377GB다. FTS true는 존재 플래그이며 전행 lexical coverage·semantic 품질 인증이 아니다.
* **비용과 제외 범위를 숨기지 않았다.** 성공4,338/HTTP시도4,383, 재시도45회는 모두429였고 공식 유한 재시도 안에서 완료됐다. Provider 보고 prompt49,679,177 tokens를 설정 단가로 환산하면 약$0.497이며 실제 청구와 재시도 이중 과금은 미확인이다. S0 whole-message hold44청크/5메시지는 송신하지 않았고, 15파일의 JSON 파싱 불가56줄은 기존 production parser와 같이 건너뛰는 기지 경고로 고정했다. 원문을 고쳐 숫자를 맞추지 않았다.
* **교체 도구는 준비·독립 검토까지만 마쳤다.** 세대에 묶인 비공개 일회성 pinned→pinned 도구에서 DB 디렉터리만 교환하고 기존 DB·메타·다른 축을 보존하도록 했다. 자식 비정상 종료 때 writer lock을 남기는 경로, 코드·측정 후보 바인딩, 예측 가능한 임시파일 제거를 교차 검토로 보완했다. 최종 격리 실행의40 subject/300 assertion·실패0과24개 kernel 경계 사실을 로컬 원문으로 인수했다. SIGKILL은 전원 손실 증명이 아니고 native LanceDB는 이 fixture에서 열지 않았다. 임시 도구·원문 영수증은 로컬에 보존하며 공개 제품 기능으로 배포하지 않는다.
* **이 태그는 production 채택이 아니다.** 실제 교체 도구의 production check/apply, 새 후보의 실사용 전환, Oracle 게시, warm 보류 해제는 아직 실행하지 않았다. 원문·annex·기존 DB·사고/검수 영수증을 보존하고, 이후 별도 승인 시 check→교체→native 검수→inspect를 단일 실행자로 진행한다.

### OpenClaw 업그레이드 검수 — 확인한 것과 빈칸

* **OpenClaw 2026.11.3의6 configured 봇을 적용 없이 검수했다.** Export snapshot10,163행 모두 Qwen3-Embedding-8B/4096d·chunking v6·clean rebuild marker였고, staged delta 전행에서4096 finite 요소와 정상 norm을 집계했다. 기존 staging을 먼저 보존했고 import·watermark 변경·upstream 재색인·prune·게시를 하지 않았다. 이는 스냅샷의 벡터 형식 확인이지 원문 전체 coverage나 검색 유용성 판정이 아니다.
* **상태 조회가 막힌 것을 정상으로 포장하지 않았다.** Plain memory CLI는 실행 중 Gateway의 offline ownership 경계에서 거절됐다. 같은 버전의 설치 dist를 읽어 공식 live `memory.status` RPC도 찾았지만, 실제 경로가 SQLite 쓰기 초기화를 거치므로 읽기 전용 검수에서는 호출하지 않았다. Identity-valid·dirty·mem-lag는 미측정이다. 현재 증거만으로 추가 upstream 전량 재임베딩을 권하지 않으며, 우리 수집본 갱신도 별도 적용 게이트로 남겼다.

### 얇은 소비자 면의 수선

* **memory-sync의 작은 가격 예시를 비용 상한처럼 읽지 않게 고쳤다.** 기존 행이 있어도 미확인 backlog는 비용 확인 없이 송신될 수 있다. 첫 사용·파서/정책 변경·미확인 backlog는 authority workbench에서 증분 견적과 과거 전체 candidate plan을 구분하고 전체 범위·비용을 수락한 뒤 진행하도록 연결했다. 연결 실패의 local fallback에도 같은 선행 게이트를 적용했다. API0와 무부작용을 구분하고 archive의 운영 전 대기 문구를11/3의 한정된 실제 영수증에 맞췄다.
* **모델 명부와 팀 책갈피의 경계를 실제 소비면에서 확인했다.** `MODELS.md`는 기본 Pi/medium과 버전 명시 Entwurf Claude 구독 모델을 안내한다. Fresh의 exact curated-ID 검사가 `:medium` 접미사를 창 생성 전에 거절한 원문과 Pi 기본 설정을 대조해 예시를 순수 모델 ID로 정정했다. 두 집 Opus와 단일 Sonnet의 정확 callback·owner record를 확인해 gitignored `team.json`에 기록했다. 책갈피는 권한·liveness·라우팅 설정이 아니며 이 태그에 싣지 않는다.
* **README에 비용·후보/채택·팀 경계를 짧게 연결했다.** 추적 스킬47개와 이름 집합47개의 양쪽 차집합0을 재계산했다. 모델·기억·원문·테스트 도구의 합을 정체성이나 새 하네스로 소개하지 않았다.

### 이전 태그 이후의 닫힌 변경

* **사용하지 않던 session-recall을 은퇴시키고 이식 경계를 보고하게 했다.** `1c5b893`·`d78f2cb`. 지원 Pi package 목록과 compat를 제거하되 다른 기기의 사용자 소유 등록은 자동 삭제하지 않는다. String/object 등록·dangling compat·잘못된 설정을 읽기 전용으로 탐지해 정확한 제거 안내와 nonzero로 보고한다.
* **Pi1.5.2+ 참조 설정과 구독 레일을 정리했다.** `a81b341`·`9389087`·`89936b3`·`722d749`·`0c7fc2a`. Entwurf Opus/Sonnet5.5의 truthful1M 문맥에 reserve500k를 지정한 모델별 compaction 참조, Terra 기본 모델, Codex/Claude/agy Gemini bucket 쿼터와 현재 모델 명부를 반영했다. 설정 소스 공개가 기존 프로세스 재적재나 live 적용을 뜻하지 않는다.
* **하네스 관측을 날짜·SHA·영수증이 붙은 데이터로 세웠다.** `38d4b48`. `harness-dashboard/`는 관측·정정·지표·흐름을 보는 정적 viewer이고 채택 판정이나 성능 순위가 아니다. `harness-bench`의 갱신 절차·증거 상태·게시 경계를 함께 남겼다. 이 컷에서 사이트 배포나 Access 변경은 하지 않았다.
* **검사 안전망과 화면 조작 문서를 좁혔다.** `e1973a0`은 독립 검증된 OpenClaw 공개 artifact의 정확 filename/checksum 한 쌍만 허용하며 주변 비밀·다른 hash·key 대입은 계속 막는다. `a9aa18a`는 tmux 표시 이름과 상대 순서 조작을 주소·liveness와 분리했다. Hook 우회나 자동 창 정렬은 넣지 않았다.
* **11/5 Oracle 인계와11/9 정상 증분은 날짜가 있는 닫힌 운영으로 남겼다.** `9c0d7c9`·`4276bf5`와 당시 원문 인수 기준, Oracle FTS 채택은 완료됐고 이전 세대는 보존됐다. 11/9에는 sessions118,191/가든11,240/OpenClaw10,824 unique·4096d를 양쪽에서 검증·게시했다. 보존 archive932행을 유지하고, 백업·실재검사 뒤 확정 superseded84행만 정리했다. 그때의 freshness·native FTS 건강성을 오늘 새 후보의 반영이나 전행 검색 품질로 확대하지 않는다.

### 이번 컷의 오프라인 확인

* Release-note extractor7건, 은퇴 Pi package의 합성8상태×2회·실제 Pi 시작 전 smoke 거절3건, dashboard 데이터 검증·로컬 build, Bash/Python/JSON 문법과 diffcheck를 확인했다. 스킬47/이름47·양쪽 차집합0, memory-sync4,088B/description579자, private 책갈피 제외와 이전 CHANGELOG bytes 보존도 확인했다. 이는 오늘 공개 문서 컷의 검사이며 실제 하네스 설치·quota API·사이트 배포·production 채택을 재실행한 것이 아니다.

## v2026.11.5 — 기억의 빠진 검색문과 안전한 수선

### 이미 모은 기억을 찾는 문

* **OpenClaw의 빠진 단어 검색문을 노트북 운영 DB에서 열었다.** Andenken `4ac84bb`의 코드와 `8cf6a2c`의 인수 기록을 바탕으로, GLG의 명시 승인 아래 BG18015가 6초/exit0으로 FTS 생성·필수 검증·보존 검사를 마쳤다. 벡터만 있던 축에 기존 text로 BM25 색인을 더했으며 재임베딩·유료 query 호출은0이다. 10,518 unique/4096d·전체 id/text digest와12개 row/vector payload 파일의 SHA가 그대로이고, 독립 regular 원본 백업도 전후 전체 hash가 같았다. 완료 DB는25파일/407,694,904B, manifest `ae55b9949e01353ea4a9aa57672d9e374646d33b70caf290ab4ed1bf4eff4216`이다.
* **준비 검수와 운영 효과의 증거를 나눠 인수했다.** Oracle의 CP3 수선본을 노트북에 동일하게 반영해 기존/전용test 타입 오류0·x64 G1 38/0·full156/0을 확인했고, ARM의 같은 합성 검수와 frozen 교차 리뷰를 대조했다. 생산에서는 별도로 `verify openclaw --require-fts`의 정확한 healthy와 실제 저장 ID에 명중한 native lexical3건을 확인했다. indexed10518/tail0 통계나 이 세 질의를 전체 coverage·hybrid 순위·semantic recall·Pi/loaded-reader 인증으로 올리지 않았다. Andenken owner도 기존 manifest·network·resource 영수증을 오프라인 재계산해 인수했다.
* **원본을 건드리지 않는 단일 실행·중단 계약을 조였다.** canonical FD8 잠금·CPU0–1·독립 백업·source 고정 아래 실행했고, timeout 뒤 자식 group 종료·영수증 보존, observer 수렴 뒤 최종 판정, 사라진 process group 재신호 금지 경로를 함께 읽어 수선했다. 최대 owned408,358,912B/최저 free22,540,128,256B는10회 표본 관측이지 hard cap이 아니다. network trace의 outbound0도 사후 관측이며 방지벽을 뜻하지 않는다. 실행/핵심 hash와 한계는 `docs/storage.md`에 남겼다.

### 사고를 숨기지 않고 시험의 경계를 세웠다

* **fixture가 실제 Oracle 검색 사본을 덮은 사고를 복구하고 증거를 보존했다.** PATH stub을 빠져나간 전송이 replica를 합성1행으로 바꿨고, BG16646은 양쪽 canonical 잠금 아래 fresh stage·전체 hash·원자적 교체로10,518행/4096d를 복구했다. 영향본은 양쪽에 남겼다. 이후 kernel namespace·마운트·FD·credential/network 격리 안에서 합성 검수했고, 불필요한 pnpm 실행 층을 기존 Node 도어로 뺐다. 격리 수선은 Andenken 코드의 계약이며 이 집은 실행·인수·비용과 공개 기록을 맡았다.

### 원문이 늘 곁에 있는 내부 경로와 보존

* **외장 디스크가 없어도 원문을 읽는 내부 정본을 복구했다.** 외장을 primary로 삼았던 해석을 정정하고, Oracle 원본을 `.git` raw 복제 없이 기존 archive helper·독립 annex UUID로 내부 경로에 회수했다. 3,753개 장부 원문과3,139개 참조 객체를 실제 hash로 독립 대조했고 C0/C1의 선택 경로 두 버전도 회수했다. 외장 사본은 가끔 명시 요청할 때만 복사하며 자동 mount는 넣지 않는다. 기존 source·annex·보존 세대는 삭제하지 않았다.
* **복구 뒤 세 기억축의 정상 증분을 한 번 완료했다.** C2 `4fae6345…`,3,769개 장부 source/3,175개 객체를 보존한 뒤 sessions117,096·MD11,218·OpenClaw10,518 unique/4096d를 양쪽에서 검증·게시했다. 세션 약$0.018은 실행 통계 추정이며 upstream OpenClaw 비용은 포함하지 않는다. 실재검사·백업 뒤 확정 superseded4행만 정리했고932 archive-class행은 유지했다. 이는11월4일 배치의 영수증이며 이번 태그에서 다시 실행한 일이 아니다.
* **앞선 별도 운영도 날짜별 장부로 갈무리했다.** 비공개 archive metadata 게시, 명시 승인된 Oracle old DB 퇴역과 regenerable npm cache 정리, 외장 이동과 뒤의 내부 복구를 하나의 계속된 이력으로 남겼다. 홈페이지/담당자 소개의 편집 인계와 가든 export 경계도 보존했다. 이미 실행한 작업의 기록이지 새 삭제·정리 권한이 아니다.

### 새로 더한 내용만 검사하는 안전망과 다음 주자

* **secret scanner가 diff metadata·삭제 줄을 새 비밀값으로 오인하던 경로를 수선했다.** `2d1fad7`은 모든 경로의 실제 추가 내용만 gitleaks stdin으로 검사하며 identity allowlist가 secret 검사를 우회하지 못하게 했다. 합성 저장소의 hunk context·삭제·추가·allowlist·추가 plus 경로를 staged/range 양쪽에서 회귀로 고정했다. hooksPath·실제 repo 모드·unsafe flag를 바꾸지 않았다. 이번 컷의 API-0 출하 gate에서 추가내용 staged/range10건·release extractor7건·Bash 문법·닫힌 항목/과거 CHANGELOG 불변 대조가 통과했다.
* **GLG가 양쪽 태그 릴리즈와 Oracle 운영 인계를 승인했다.** 이 컷은 노트북 FTS 준비 완료까지다. Oracle 적용은 Oracle agent-config 코디와 그쪽 Andenken 코디가 호환 source·완성 DB/index 수신·안전 게시·필수 검증을 이어간다. source 공개와 data 적용을 구별하며 Oracle의 재색인·authority 이전·유료 semantic query·전체 batch·새 설치·runtime 재시작은 이 컷으로 실행하지 않았다. 추가 완료 영수증 전에는 replica까지 정상이라고 하지 않는다.

## v2026.11.3 — 원문 버전 복구와 보존 전환, 세 기억축의 실운영

### 세션 정본의 보관 계약과 실행 면

* **정본 버전·장부·실제 SHA를 대조하는 v1을 정리했다.** `190bf95`·`983d26d`. 원문은 비공개 git-annex 내용 객체로 보관하고 Git은 포인터와 기존 장부를 연결한다. 별도 서명·작성자 인증·임베딩과 원문의 완전한 세대 일치는 선행조건이 아니다. 명시적인 전체/global 배치에서 수집·장부 갱신 뒤 한 번 checkpoint하고, 자동 local warm마다 커밋하지 않는 경계를 두었다.
* **기존 memory-sync에 보관 helper를 더했다.** `2e095ad`. preflight·checkpoint·bundle·receive·merge-log·verify는 기존 Git/git-annex와 장부를 묶는 관리자 호출면이며 새 스킬·기억 DB·인증 체계가 아니다. 숨김 경로의 raw Git 입장을 막고 `thin=false`인 unlocked 원문의 regular 형태·실제 SHA와 key를 대조하며, 합성에서 원문 inode 보존을 관측했다. caller의 실제 FD를 상속한 custody lock, canonical main의 같은 이력 수용, 양방향 위치 로그와 별도 reader의 두 버전 회수를 합성 검증했다. staging 원복과 commit/ref 변경 뒤의 부분 상태를 구별하며 자동 ref rollback·내용 drop·GC·원격 push는 하지 않는다.
* **교차 검수에서 실패 경로를 보강했다.** 기존 16건 통과 뒤 보유 객체의 예산 이중 차감·부모 symlink 우회·annex의 늦은 종료 실패·index 원복 실패를 재현해 수선했고, 명시 FD의 읽기 단계 검증·원문 leaf·빈 검수 범위·Git boolean·요약 JSON의 경로 노출도 회귀에 넣었다. 코디의 독립 재실행에서 25/25가 통과했다. 앞선 숨김 경로 입장 시도는 커밋 전에 중단하고 원문 무변경으로 unstage했으며, 생긴 Git 사본은 전 객체를 보존한 압축 표현으로 옮겼다. 이 합성 검증을 실코퍼스 운영 완료로 읽지 않는다.

* **실행 뒤 automatic-maintenance 사전검사를 강화했다.** `8d325ee`. repo-local 및 effective `maintenance.auto`가 모두 Git boolean false여야 archive preflight가 통과한다. 빈 false 값은 Git의 의미를 따르고, 미설정·true·잘못된 boolean·상위 override는 exit10으로 거부한다. 기존25건에 두 회귀를 더한27/27을 구현자와 코디가 별도로 실행했고, 원본 helper에서 새 두 검사가 실패한 red 결과는 구현자 영수증으로 인수했다. 실제 배치의 이전 e2 helper 영수증을 새 가드의 운영 시험으로 소급하지 않았다.

### 비공개 예외와 얇은 공개 안내

* **비공개 session 저장소만 이름 검사 예외에 추가했다.** `b5398ba`. GLG의 명시 승인과 GitHub private 확인 뒤 정확한 origin 하나만 기존 named-private 목록에 더했고 비밀값 검사는 유지했다. origin·유사 이름·합성 비밀값 12건과 실제 장부 검사가 통과했다. Oracle 코디도 같은 패치와 12건을 독립 검증했으며 scanner bytes가 같음을 대조했다. hooksPath·모드 파일·우회 flag는 바꾸지 않았다.
* **README와 docs의 설명문을 영어로 맞추고 세션 정본의 목적을 소개했다.** `983d26d`. 기존 command fence와 URL을 보존했다. memory-sync는 두 호출·비용·중단 규칙의 43줄/약3.6KB로 줄이고 긴 운영 설명과 helper 계약은 기존 문서로 옮겼다. 도구의 합을 정체성으로 설명하거나 새 스킬 목록을 늘리지 않았다.

### 명시적인 native review와 닫힌 provider 시험

* **durable native review 준비 도구를 더했다.** `ba8df8f`. 명시 요청과 대상이 있을 때 같은 대화에 rubric·정확한 범위·프로젝트 지침을 돌려주며 별도 reviewer/model·자동 수정·PR checkout·대화 분기를 만들지 않는다. SDK1.4와 임시 저장소의 API-0 합동74건, rubric parity와 기존 classic 파일 보존을 확인했다. GLG의 재시작 뒤 도구 노출과 대상 확인도 관측했지만 vendor TUI 전체 흐름이나 리뷰 품질 인증으로 확대하지 않는다.
* **Claude provider 시험은 비채택으로 닫았다.** `71ad64d`·`21739d9`의 시험 영수증은 보존하고 `612b505`의 제거·명부 정리 판정을 따른다. 기존 설정과 classic review는 유지했다. 이번 태그가 그 provider를 다시 설치하거나 사용을 재개하는 승인은 아니다.

### 실제 보관·보존 전환·전체 증분 영수증

* **양쪽 실코퍼스에 C0를 입장하고 C1까지 버전을 보존했다.** C0 `c741a97e…`의 원문3744개를 양쪽에서 객체 검증했고, 서로 다른 annex UUID·regular unlocked 원문·원본 inode/SHA 보존을 확인했다. 실제 global 배치가 만든 C1 `8fe911ac…`는 양쪽 main이 같고 원문3753개/6,308,719,987B다. 새24 key/480,552,373B를 Oracle에서 수용·검증하고 역방향 위치 로그를 합친 뒤에만 인덱스를 게시했다. 원문 저장소의 GitHub metadata push는 별도 승인을 기다리며 실행하지 않았다.
* **선택한 한 파일을 독립 reader에서 두 버전으로 실제 복구했다.** C0와 C1에 공통으로 있고 내용이 바뀐 JSONL 하나를 각 commit의 장부와 대조했다. 884,202B와1,265,962B의 실제 SHA/크기가 각각 자기 장부와 같고 두 SHA는 달랐다. 전체 checkout/get 없이 선택 경로만 회수했고 reader만 정리했다. producer의 HEAD·index·config는 불변이며 annex의 last-index는 이동한 한계를 함께 기록했다. 원문·기존 객체·old pack은 보존했다.
* **후보를 양쪽에서 실제 보존 전환했다.** 새v80/114,889행/242파일/2,044,858,239B를 같은 inode 이동으로 활성화했고, 기존v4278/121,842행/1133파일/9,280,475,397B와 원래 metadata/absence를 retained에 보존했다. 양쪽 old/new의 전후 전체 tree SHA·native ID 집합·차원·메타데이터를 대조했다. Oracle 새 staging 전송의30분 timeout 뒤에는 프로세스 종료와 소유 inode·부분 파일 상태를 측정하고 그 staging만 통제 재개해 전체 검증을 마쳤다. production old DB를 덮어쓰거나 9GB 사본을 추가하지 않았다.
* **정상 global 세션 증분을 한 번 실행하고 양쪽 v106을 확인했다.** 24파일에서4358청크를 갱신해115,920 unique/3109 source files/4096d·orphan0·error0을 검증했다. fresh native의 ID 집합과 session/durable/policy/S0 네 metadata SHA가 양쪽에서 같았고 durable103행·S0 held44를 유지했다. 세션 API83회/약1508K tokens/약$0.015는 실행 통계의 추정치이며 총청구액 인증은 아니다. FTS는111,562 indexed/4358 tail로 정상 증분했고 전체 재작성·sessions optimize는 하지 않았다. 최저 관측 free5,539,155,968B는5GiB 이상이며1초 관측 사이의 절대 최저를 보장하지 않는다.
* **가든과 OpenClaw도 순서대로 검증·게시했다.** 가든은 신규0/11,218 unique/4096d·orphan0이며 Oracle의36개 mtime-only 의심도 모두 payload hash가 같았다. 양쪽 garden HEAD도 같았다. OpenClaw는 valid-identity bbot의 일반 증분 뒤 재회수해 활성6봇 clean을 확인했다. 회수 자체는 embedding API0이고 upstream bbot의 별도 비용은 이 통계에 포함하지 않는다. live 재검사·전체 vector 백업 후 superseded-confirmed1행만 정리해10,400 unique/4096d를 양쪽에서 검증·게시했고 session archives932행은 유지했다. OpenClaw source paths610개는 원래 verify의 로컬 존재 검사 대상이 아니다.

* **두 집의 운영 문서를 실제 상태로 맞췄다.** Andenken `v2026.11.3`/`06e923be` 코드로 실행한 영수증은 보존하고, 후속 `aacd839`는 authority skill·실제 helper fixture·NEXT 세 파일만 바꿨다. managed custody·checkpoint/게시 순서·global/full skip 거절과 local의 no-HEAD-binding을 명시했고 새로운 runtime/API/data 작업으로 확대하지 않았다. 이 집 최종 gate에서 committed helper27, hook12, release extractor7, durable API-0 SDK74/skip0이 통과했다. Andenken owner의 새 helper 실제 접점6/6·정책 tsc fence·full tsc 결과도 코드 diff와 로그를 읽어 인수했다.

### 보존의 한계와 남은 유지보수

* **pack 불변 주장을 철회하고 객체 내용 보존을 확인했다.** 첫 실제 merge-log 중 Git2.54가 physical pack을 교체했다. 원인 trace는 없으며 automatic maintenance는 가설이다. 이전에 보존한3128개 Git 객체의 내용을 전량 재해시해3128 ok/0 bad를 확인했고 두 corpus에 repo-local maintenance.auto=false·gc.auto=0·gc.pruneExpire=never를 명시했다. 이는 pack 고정이나 수동 gc/repack 금지가 아니다.
* **OpenClaw compact는 용량 때문에 보류했다.** native 논리7조각/small7·활성 파일204,724,827B에 비해 당시5GiB 기준 위 여유는 약194MB여서 재작성·임시 출력의 피크를 안전하다고 판단하지 않았다. freshness·복제 완료와 defrag 보류를 구별하며 의심 파일·원문·old DB·annex key를 삭제해 공간을 만들지 않았다.
* 기존 loaded runtime/cache·human usability·S6 후보 검색 miss를 전체 PASS로 바꾸지 않았다. durable은 이미 승인된 closed snapshot의103행이며 현재 live 대화의 추가 수집을 뜻하지 않는다. 전체 rebuild·비용 gate 우회·새 형제·runtime 재시작·원문 공개·임의 drop/prune/gc는 수행하지 않았다. 기존 #28/#30/#31과 FACTORY 초안은 별도 보류다.

## v2026.10.31 — EKG 조회의 문과 소켓, rename 소비면

### 기존 Emacs 스킬로 EKG를 읽는 계약

* **EKG 조회 API를 기존 Emacs 스킬에 연결했다.** `7597106`. doomemacs-config의 공식 EKG/triples 기반 `agent-ekg-notes`·`agent-ekg-read`·`agent-ekg-tags` 계약을 읽고 태그 AND·실제 날짜 태그·integer/string ID 보존·페이지 전 total·hidden/count·실패와 정상 빈 결과·출처를 안내했다. 원문 조회는 inline 실행이나 URL 취득이 아니며 새 스킬·CLI·플러그인·쓰기 API를 만들지 않았다. 기존 Org용 `ec`의 소켓 선택 계약은 유지했다.
* **주입된 컨테이너 소켓을 보존하고 본문 전에 headless 대상을 확인하도록 수선했다.** `61ea588`. 문서 안의 작은 `ek` helper는 `PI_EMACS_AGENT_SOCKET`의 절대 경로를 보존하고 unset/empty만 host `server`로 기본화한다. 이름 `pi`/`user`는 접속 전에 거절하고, 다른 경로도 같은 Lisp 식에서 server-name과 공개 API 세 문을 확인한 뒤 요청을 평가한다. 설정된 native RPC가 있을 때와 기존 exec/shell 경로를 나누며 배포 설정의 client 경로를 사용한다. PATH·고정 Nix store hash·GUI 우회·새 플러그인을 가정하지 않는다. 이 가드는 우발적 오접속 방지이지 권한 샌드박스가 아니다.
* **처음의 잘못된 검증 기준도 함께 정정했다.** 모든 주입 소켓을 host 별칭으로 덮어쓰던 16건 기준은 컨테이너의 절대 소켓을 다루지 못해 폐기하고 역사 영수증으로만 남겼다. 새 합성 검사는 경로·client·인자 보존60건과 GUI 이름 사전거절24건, 생성 guard480건으로 바꿨다. 잘못된 서버 identity·변수 미정의·API 누락 때 본문 호출0과 typed ID·AND·날짜 인자 보존을 확인했다. 실제 봇 argv가 확인되지 않은 상태에서 이 문서 결함을 봇 실패의 확정 원인으로 쓰지는 않았다.

### sorge-config rename의 소비자 수선

* **`forge` 스킬 이름은 유지하고 소유 저장소 rename을 따랐다.** `b6f00e3`. 상대 심링크와 `run.sh`의 clone/skill 매핑, README/docs의 현재 소유 표기를 `sorge-config`로 맞췄다. 옛 `forge-config` 이슈와 날짜별 관측을 지우지 않았으며 사본 스킬이나 별도 동기화 레이어를 추가하지 않았다.
* **시간축은 과거 키를 보존하고 새 공개 remote를 분류했다.** `skills/timeline/scripts/domains.json`에 새 remote를 더하고 기존 분류와의 동등성을 회귀로 확인했다. 합성 HOME의 실제 setup-loop·상대 링크·소비자 링크 체인을 검사하는 회귀5개를 추가했다. 원격 checkout의 진행 중 rename 작업과 EKG 인계도 담당자가 함께 보존해 출하했다.

### 검증·Oracle 수신·남은 경계

* 출하 영향면에서 EKG의 격리84셸/480guard, linked-skills5, 서버 판정15, env-links3, timeline 합성 회귀, release extractor7과 Bash 문법을 확인했다. EKG 검사는 네트워크 차단·합성 HOME·실제 home 비가시 환경의 public wrapper와 가짜 backend이며 개인DB·실제 RPC는0이다. doomemacs 코디도 별도 재실행과 실코드 대조로 수락했다. 옛 CHANGELOG 절과 스킬의 검수된 bytes는 이 문서 컷에서 바꾸지 않았다.
* **Oracle의 파일 수신과 routing-only 현장 수락은 코디의 실측 보고로 인수했다.** 최종 `61ea588`·스킬 `aedc86c3…`가 host/container 공유 파일에서 같고, 문서 첫 Bash 블록 그대로 `/run/emacs/server`를 보존한 `ek 't'`가 성공했다는 영수증이다. 이 집이 현장에서 재실행한 것은 아니며, `t`는 대상과 API 문의 확인이지 노트 조회·DB 가용성·Syncthing 완료의 증거가 아니다. 이후 GLG가 전달한 봇의 ‘절대 소켓으로 바꿔 재시작 없이 AND 조회·원문 기반 요약 성공’ 답변도 코디 경유로 인수했다. 이는 전달된 봇 자기보고이며 실제 argv/tool trace의 독립 열람이나 최초 오류 원인의 소급 확정은 아니다.
* 조회 API는 SQLite 파일의 물리 불변이나 동시접속 안전 보장이 아니다. EKG 공식 연결의 bookkeeping과 단일 소유·close/backup/sync 인계 경계를 남겼다. Forge owner의 잔여 표기/credential-helper 후속, 개인DB·운영 서비스·runtime 전환·임베딩·새 플러그인 및 Andenken #18 STOP은 이 태그로 완료·재개하지 않았다.

## v2026.10.30 — 짧은 현관과 협업의 좌표

### README와 운영 문서

* **README를 651줄에서 191줄로 줄이고 긴 설명은 docs 7개로 분리했다.** 본문 크기는 약102KB에서21KB로 줄였다. 소개·빠른 시작·스킬과 문서 길잡이를 앞에 두고 설정·확장·기억 운영·시험소의 긴 설명과 날짜별 관측은 연결된 상세 문서로 옮겼다. 원문과 상대경로·anchor·셸 예제·스킬 명명집합을 함께 확인하며, 기존 관측의 버전·날짜·미측정 경계를 새 운영 인증으로 바꾸지 않았다. 대문자 하네스 관측 문서와 native 소비자 레퍼런스의 자리는 유지했다.
* **커밋에 함께한 형제와 작업 기기를 남기는 습관을 더했다.** 홈 커밋 규칙과 `commit` 스킬에 `Worked on <device> with <garden-id>, <garden-id>.` 본문 문장을 영어로 추가했다. 기기는 `~/.current-device`에서 읽고, 모델명 없이 이미 아는 참여 ID만 나열한다. ID를 모르면 기기만 남기며 목록을 채우려고 세션·record를 뒤지거나 과거 커밋을 고치지 않는다. 책임·감사·대화로 돌아갈 좌표이지 강제 장부·모델 크레딧·자동 team.json 관리가 아니다.

### 이전 태그 이후의 Cloudflare 가이드

* **Workers Builds의 실패 판독과 서비스 영향을 나누는 공통 가이드를 남겼다.** `f05f103`. `skills/cloudflare/BUILDS.md`와 스킬 진입점에 공식 cf·wrangler의 조회 경로, beta.24 기반 문서/영향면 실검수의 범위, audit pagination과 telemetry 판독 한계를 정리했다. 당시 승인된 로컬 CLI 갱신과 문서 검수의 기록이며, 이 cut에서 Cloudflare API·배포·권한·pin 변경이나 재배포를 새로 실행하지 않았다.

### 검증과 실행 경계

* 원문 이동 대조, 로컬 Markdown 경로·anchor, 셸 helper 코드블록 바이트 보존과 Bash fence 3개의 문법, tracked skill47개와 README named-set47개의 양쪽 차집합0을 독립 확인했다. 이전 README anchor는 짧은 목적지 표로 유지하고 활성 Markdown 진입점은 새 문서로 직접 연결했다. 옛 CHANGELOG 절은 재작성하지 않았다.
* 현존 Entwurf checkout(HEAD `c9b3c4b`, Pi1.4.0 SDK)에서 native env/BG44/44·skip0, peek163/0, recap40, 서버 판정15, env-links3, release extractor7, quota11, browser mock5가 통과했다. 합성 HOME·faux 모델·오프라인 검사이며 설치된 npm artifact·운영 TTY·벤더 모델·모든 loaded bytes나 공급자의 전체 qualification을 인증하지 않는다.
* 문서·스킬 지침 snapshot이며 새 runtime/SDK 설치·재시작·임베딩·live Cloudflare API 호출은 수행하지 않았다. Andenken #18 STOP과 기존 보류 연구·운영 전환은 그대로 남겼다.

## v2026.10.27 — Entwurf 0.45 소비면, 경험 기억과 현재 모델 명부

### 기억의 목적과 시험소의 역할

* **기억축을 기술이 아니라 목적에서 나눴다.** `9720cf8`. agent-config는 전체 기억축의 생성·활용과 외부 평가를, Andenken은 기억자산의 가벼운 검색 표현을 맡는다. 원문 앞뒤에서 과거의 고민·조건·선택을 되짚고 현재 판단과 인간의 성장에 활용하는 관심을 AGENTS·ROADMAP에 남겼다. 과거 답 모사나 단순 사실 회수만으로 목적 달성을 주장하지 않으며, 임베딩 고수·폐기나 새 벤치 실행을 결정한 것은 아니다.
* **Letta Code와 FrontierMemory를 열 번째 관측 대상으로 등록했다.** `5bf7ced`. `LETTA.md`·README·harness-bench가 제품, 기억 정련, 검색, native durability와 시민 계보를 구별한다. 공개 소스와 독립 공동읽기·작은 합성 검사로 발표 실험과 현행 공개 프로토콜의 조건 차이를 확인했으며, 순위 재현·설치·실제 모델 벤치마크나 채택은 하지 않았다.

### 일상 도구의 최소 수선과 현행 명부

* **pipefail 아래 서버 판정의 거짓 developer 폴백을 고쳤다.** `920e888`. allowlist 생산자를 끝까지 받아 성공 여부를 먼저 확인하고 literal 비교하며, 빈 목록·주석만인 목록을 정상 처리한다. 반환값 server/developer/read-error를 분리하고 preflight·Pi·Claude 선택 블록이 읽기 오류를 전파한다. 격리 HOME에서 실제 함수·선택 블록을 검증하며 setup이나 live 설정은 바꾸지 않았다.
* **browser-eval의 성공 뒤 잔류 연결 타이머를 해제했다.** `724979f`. Promise.race가 취소하지 않는 5초 타이머를 저장하고 연결 성공 직후 clearTimeout하는 최소 변경이다. 브라우저 없는 모의 성공 경로에서 HEAD 약5초→수선본 수십ms, 동일 stdout/exit0을 코디와 독립 검수자가 각각 확인했다. 5개 회귀 및 별도 12-case 비교에서 연결 timeout·거절·탭 부재·평가 오류·출력·긴 비동기 평가의 기존 경계를 확인했다. 실제 Chrome·로그인 계정·프로필에서의 통합 검증은 아니다.
* **MODELS를 현재 호출 명부로 맞췄다.** `d78728f`. Pi 목록에서 `openai-codex/gpt-6.1-terra`의500K context·128K max output·thinking/images를 확인하고, GLG 제공 pit=Terra/medium·pis=Sol/medium·pish=Sol/high 매핑과 공통 인자 전달을 반영했다. 별도 `openai` provider의 동명272K와 혼동하지 않는다. MODELS에는 변경경위나 폐기모델 tombstone을 남기지 않았고 실제 셸 파일은 바꾸지 않았다.
* **종료된 Z.AI 구독을 quota 활성 계약에서 제거했다.** `d78728f`. 전용 자격증명 접근·endpoint·파싱·rail 등록과 문서/도움말을 제거하되 Codex의 공통 PI_AUTH와 Claude/Codex/Grok 동작은 보존했다. 구 zai 캐시가 있어도 활성 수집·JSON·텍스트·TUI·웹으로 되살아나지 않음을 오프라인 검사했다. 실제 자격증명·키·캐시 파일 삭제, live quota API 호출이나 실행 중인 옛 프로세스의 재적재는 하지 않았다. Upstage의 현행 명부 역할도 유지했다.

### Entwurf 0.45 소비면과 실제 협업

* **루트·native 소비자 README를 공급자0.45.0 계약과 맞췄다.** 공개 CHANGELOG·AGENTS·API에서 ENTWURF.json의 추출된 지침 정본, bridge9개/Pi7active+2hidden/durable8개, Pi1.4 SDK, Pi/Claude Code의 보이는 same-id resume·명시 요청 전용 retire, agy native-push pause를 읽었다. 도구 수·생명주기·rail 안내는 과거부터 쌓인 소비자 문서 드리프트의 수선이며, 0.45의 지침 중앙화가 새 도구·권한·라우팅 변경은 아님을 명시했다. native README의 현행 공급은 owner 계약에 연결하고 0.36/SDK1.2의44/44는 역사로 보존했다. 이번1.4 API-0는 별도 날짜의 좁은 검사이지 모든 loaded bytes나 전체1.4 수용 인증이 아니다. skills47개와 명명집합47개의 양쪽 차집합0, 현재 모델과 기억축·소유 경계도 확인했다. 버전을 pin하거나 공급자의 설치·runtime 설정을 가져오지 않았다.
* **실제 일감으로 호출·회신·후속업무의 일차 수용을 관측했다.** GLG의 설치 보고 뒤 durable caller→native Claude Code Opus·Pi Sol·native Claude Code Sonnet에서 정확 callback, 요청·회신, helper 구현·독립 검수, 모델/quota 후속 구현과 임베딩 결과 인수까지 이어졌다. 코디의 관측 보고와 Entwurf 코디의 실제 인수회신을 근거로 삼았다. 전 rail·장기·crash/recovery·exactly-once·기억 품질이나 모든 loaded bytes의0.45.0 인증으로 확대하지 않는다. Grok/ACP는 이번 관측에서 실행하지 않았다.

### 닫힌 기억 운영과 남은 경계

* **명시 요청된 세 축 통상 증분과 Oracle 반영을 마쳤다.** 실행자 운영로그를 코디가 교차검수해 sessions118,313/md11,183/OpenClaw9,619행의 양쪽 검증·발행을 인수했다. 첫 sessions provider timeout은 해당 실행의 publish를 중단시켰고, 승인된 동일 명령의 직렬 재시도 뒤 완료했다. md 후보 중15개의 정상0chunk 제외도 확인했다. 전면 재구축이나 새 live durable snapshot 수집이 아니며, timeout 원인·실제 총청구액·전체 검색 품질을 인증하지 않는다. 이 문서 준비에서 임베딩을 재실행하지 않았다.
* **Andenken #18 용량 분석은 STOP으로 남겼다.** 목적 정렬·metadata 분류·검사자산 보존까지와 실행 미완료를 구별한다. 합성 old의 선택4 관측은 전체 trace guard 실패를 뒤집지 않으며 fresh는 실행하지 않았다. 참조 union 밖 bytes는 삭제가능량·실제 회수량이 아니고, 보호·검색 품질·현재 live 상태의 인증도 아니다. 새 분석·삭제·GC·optimize·재처리·벤치 실행은 새 요청 없이는 재개하지 않는다. Cloudflare 후속과 기존 보류 연구도 이 cut의 실행완료로 옮기지 않았다.

### 준비본의 직접 오프라인 검증

* native env/BG 소비자44/44(skip0, Entwurf0.45.0 checkout/Pi1.4 SDK·합성 HOME·faux 모델), entwurf-peek163/0, session-recap40, 서버 판정15, env-links3, release extractor7, quota11, browser-eval5를 확인했다. README shell 예제의 stub argv·공백 인자 전달, 로컬 Markdown 링크·펜스·skill named-set, shell/Python syntax·diffcheck도 검사했다. 이들은 새 설치·벤더 모델 턴·실제 Chrome·live quota·공급자의 전체 release qualification을 대신하지 않는다.

## v2026.10.22 — Entwurf 0.41 호환 스킬과 라이브 형제 선택

### strict reader와 재개 안내 — 정상 identity를 보존하며 소비면을 맞췄다

* **V3 `attachIncarnation`을 엄격하게 읽도록 맞췄다.** `a5a075b`. 알려진 키 하나만 추가하고 absent는 null, present는 null 또는 정확히 32자리 소문자 hex만 허용한다. 다른 unknown key 거절, 같은 fd의 regular-file/O_NOFOLLOW 검사, filename/body 일치, native ID 유일성 및 schema-invalid rival 배제 순서는 유지했다. arm revision은 identity·liveness·사용자 권한이 아니다. record 수정·삭제·fresh-cut으로 우회하지 않았다.
* **합성 회귀와 실제 metadata 읽기의 범위를 구별했다.** 수정 전 새 fixture를 포함한 163 checks 중 13개가 실패했고, 최소 수선 뒤 163/0이었다. 독립 검수와 Entwurf 코디의 별도 163/0 재현은 그들의 영수증으로 인수했다. 별도 승인된 설치 스킬 경유 기본 `certify_records` 1회는 1,847 records/defects 0, 지정 검증 시민 3개 수용이었다(Pi/durable arm null, CC arm 32lowerhex). 전사·SQLite·프로세스 생존이나 전체 rollout 검증이 아니다. 기존 nullable model/transcriptPath 누락 처리의 TS와 Python 차이는 이번 delta 밖 관찰로 남겨 전체 parser 동등성을 주장하지 않았다.
* **owner 기능과 로컬 precheck의 범위를 분리했다.** `e007e01`. Entwurf는 tmux에서 Pi/Claude Code same-id resume을 지원하지만, 이 mirror의 socket/transcript 기반 resume 추천은 Pi-local이다. CC의 unprobed/inactive는 dead 증거가 아니며 owner의 fresh record·matching dead-owner arm 검사는 기계적 적격성이지 operator 요청 권한이 아니다. CC 재개가 옛 model/permission 옵션을 복원한다는 오독도 막았다. Python classifier·liveness는 확장하지 않았다.
* **라이브 형제를 찾는 기존 전체 조회 경로를 연결했다.** `63b6aa1`. MCP의 최신 32행에서 빠졌다고 부재로 판단하지 않고 `entwurf peer-facts`로 정확 cwd·backend·현재 rail 근거를 확인한다. model null은 정보 부재이며 유일한 라이브 후보의 자기보고로 정체성을 확인한다. `send?`는 owner 사실 조회를 요구하는 미확인 표기로 바꿨고, old-ID 대체·임의 재개·포괄 start-key 오류의 원인 단정을 막았다. 당시 119/5→119/0 및 Opus 교차검수는 해당 변경의 날짜 붙은 근거다.

### 기존 문을 바로 쓰는 기억·일상 스킬

* **선택한 검색 히트에서 기존 원문 읽기로 돌아가는 문을 드러냈다.** `d3a5e50`·`28be170`. CLI file/line과 Pi native sessionFile/lineNumber를 기존 Andenken `excerpt:session`에 연결했다. JSONL의 물리 줄과 durable snapshot entry ID를 혼동하지 않고, 인용·채택·현재 판단 적격성과 행동 권한을 구별한다. 검색을 되풀이하거나 새 그래프·reader·인덱스를 만들지 않았다. Pi startup freshness/native capability의 과한 설명도 실제 계약으로 좁혔다.
* **gog 일상 호출과 재인증 절차를 분리했다.** `9cda4e9`. v0.45.0 명령 표를 정리하고 OAuth 재인증·Oracle 토큰 복사의 별도 `AUTH.md`와 helper를 남겼다. 개인 grant의 제약과 실제 갱신 범위를 구별하며, 이 release에서 재인증이나 토큰 복사를 재실행하지 않았다.
* **호스트 summarize는 구독 CLI 레일만 사용하도록 정리했다.** `cc86f92`. 실행 전 종량 API 키를 지우는 wrapper와 Pi/Codex/Claude/Grok 호출 안내를 반영했다. 봇의 bundled extract→기존 턴 요약과 호스트 경로는 별개이며 공유 scrubber 변경이 봇에도 미치는 운영 결합을 유지한다. 이 cut에서 모델·전사·웹 추출을 새로 호출하지 않았다.
* **공개 프로젝트 소개와 기억축 운영 마감을 회수했다.** `0c5ffc6` 등. README·PI-DURABLE의 공개 집 소개를 정렬하고, 시각 검수·소스 검수·다른 담당자의 배포 책임을 구별했다. 아래 #16 및 #15 종료 절은 직전 태그 이후 쌓인 운영·복구 영수증이며 당시 수치와 미측정 범위를 보존했다.

### 출하와 전환 경계

* **Entwurf v0.41.0 GitHub Release와 npm 0.41.0 게시 metadata를 읽었다(10-22).** 공급자가 공개한 릴리스의 source/CI/LIVE/cut별 제외 범위는 [Entwurf v0.41.0](https://github.com/junghan0611/entwurf/releases/tag/v0.41.0)의 원 영수증이다. 이 집에서 npm archive 바이트 동일성·공급자 전체 qualification·모든 하네스 운영 수용을 새로 검증한 것은 아니다. Copilot native 검증의 명시 보류/RED와 agy의 이번 컷 제외를 PASS로 바꾸지 않는다.
* **이 태그는 agent-config 스킬/문서 snapshot이다.** 새 Entwurf/Pi 설치·빌드·재시작·재임베딩은 수행하지 않는다. 노트북은 오늘 작업 환경을 보존하며, GLG가 별도로 전환 시점을 정한 뒤 출하된 Entwurf 개발자 설치와 이 검증된 스킬 버전을 함께 가져간다. 태그·푸시가 노트북 pull/install/sync/restart의 자동 승인은 아니다.
* **미완료를 함께 출하하지 않았다.** 하네스 근황 조사 보고서는 ignored artifact에만 있고 추적 문서 반영은 별도 판단 대기다. #28·#30의 parked 연구, 원문/권한/운영 후속, 모든 장기 프로세스의 새 스킬 발견·재적재는 이 cut의 완료 항목이 아니다.

### 이번 cut의 직접 회귀

* **Entwurf v0.41.0 clean checkout `5349392`에서 소비자 offline 회귀를 실행했다.** native durable **44/44, skip 0**(faux 모델·합성 HOME·약34초), entwurf-peek **163 checks/0 failed**, session-recap **40 tests**, env-links **3 tests**, release extractor **7 tests** 모두 PASS였다. shell syntax와 diffcheck도 PASS다. 운영 원문·live SQLite·새 벤더 모델 턴은 쓰지 않았으며, npm 설치본 실행이나 공급자 LIVE/전체 qualification 재측정으로 확대하지 않는다. source/test/SKILL의 검수된 해시는 유지했다.

### #16 원본 복구·정상 증분·Oracle 복제본 교체 완료 — 10-15~16

* **옛 FTS의 자동 전환 실패를 명시적인 색인 재생성으로 해결했다.** 생성 자료와 실제 사본에서 같은 실패/복구 후보를 검증한 뒤, GLG 승인으로 andenken Opus가 원본 FTS를 재생성하고 전체16논리CPU로 optimize1회를 실행했다. 원본109347행·ID집합·source·durable103·4096차원을 유지하면서 논리 fragment15→1로 성공했다. 벡터 재임베딩 API는0이었다. 내부Rust unwrap의 정확한 필수조건까지 밝혔다는 뜻은 아니다. 신형FTS를 옛0.15가 읽지 못하는 소형검증 결과와0.40의 현재 runtime 관측을 구분했다.
* **정상 전체 증분을 마치고 원격 발행의 용량 보류를 따로 남겼다.** 세션10파일/1293청크/error0,27색인API+1dim preflight,약401Ktokens·약$0.004추정(실청구아님)이었다. 최종 sessions109509/MD11078/OpenClaw8104행은4096d이며, MD와OpenClaw는 야간 양쪽 verify·발행까지 완료했다. OpenClaw는 정상identity 증분·재회수 후 live재확인한 sup-confirmed2행만 백업·prune했고, upstream 호출·비용은 미측정으로 세션 추정액과 합치지 않았다. durable103은 기존 승인snapshot 한 건이며 자동 live수집은 없다.
* **Oracle 세션 복제본 교체로 남은 발행을 완료했다.** GLG가 낮은 최종여유를 알고 기존 Oracle세션인덱스만 삭제·교체하도록 승인했으며, 별도 공간정리는 본인이 맡았다. 양쪽 writer/sync locks와 원격 lease로 source v3846을 고정하고, 허용된 기존 inode만 제거한 뒤 숨김 사본에8.466GB를 전송했다. 양manifest를 먼저 검증하고 동일사본을 NOREPLACE승격했다. 최종 양쪽109509distinct/ID집합hash/103durable/4096d·두manifest·DB76파일 전체treeSHA가 같고 중복고아0/원문2878파일존재를 확인했다. corpus3519개 inventory와3metadata가 같고 Oracle전체 MANIFEST.sha256 검증도 통과했다.
* **중간 비교기 결함과 복구를 숨기지 않았다.** 임시 실행기가 같은manifest해시의JSON키순서를 값 차이로 오인해 공개 전에 STOP22했다. 공동정적검수에서 놓친 결함이며 전송 데이터 손상은 아니었다. 키순서 독립 비교와 동일staging inode강제guard를 고쳐 controlled resume1회로 재전송0payload 상태를 재검증·공개했다. Oracle 세션 조회불가는08:26:13~08:54:09 총27분56초였고, 최종 children·양쪽 locks/lease는 모두 정리됐다. 이 임시 실행기·원문·비공개artifact는 Git에 넣지 않는다.
* **이후의 정상 증분과 남은 운영 경계를 명확히 했다.** 추가 제품코드 변경·전면 삭제/재임베딩 없이 복구했고, 이후 정상 증분·읽기와 양쪽 발행까지 검증했다. 그렇다고 향후 모든버전·모든검색품질을 보장하지 않는다. Oracle최종여유 약2.24GB의 후속정리와 v3832보존backup 처분은GLG담당이며, 그backup을 후속 정상증분 위로 자동복원하지 않는다. 새live10파일 약106MB는 이번 v3846고정발행에 포함하지 않았고 다음 정상증분 대상으로 남겼다. 논리압축은 공간회수가 아니고 FTS unindexed1293의 새tail은 벡터 미임베딩분이 아니다. loadedPi·전체검색품질·OpenClawFTS는 별도 미측정 경계다.
* **독립 검수와 인계를 완료했다.** 이 집은 운영·유료실행을 중복하지 않고 Opus의 원문 없는 영수증 전체·SHA·권한·보존본 동일과 실행기 정적계약을 직접 확인했으며, 실무 수치는 구현자 측정으로 귀속했다. 최종 source/Oracle DBtree SHA는2363541c19788b39423c7b30d14393795962bf7343978c466124417e6cd55153, 교체 run2 metadata SHA는c4782c6a586acb46f4cbd9c8f835f8b0993d0c064ef80d986f06b33dff40bfa3이다. 공개#16·NEXT·담당자문서와 정식 Entwurf코디b22677에 완료근거·중간실패·한계·후속범위를 회수했다. GLG의 양쪽 commit/push승인으로 문서만 마감하며 새tag·release·dist배포·재시작을 추정하지 않는다. 오전GLG시청중이므로 중복DM0이었다.

### #16 진단과 퇴근 인계 — 10-15 오후, 원본 수선은 집에서 판단

* **정상 FTS 0건과 실패를 구분하는 소비자 계약을 문서화했다.** 새 source의 `diagnostics.fts`·`degraded`와 cross-axis fallback의 뜻을 설명하며, 옛 runtime에 필드가 없다는 이유로 정상이라고 판단하지 않는다. 래퍼 코드는 바꾸지 않았다. Andenken의 격리 fixture·안전 진단·논리/물리 측정 수선은 이 집의 직접 API-0 회귀에서 PASS였고 임시 compiled gate는 구현자의 영수증으로 구분했다. 커밋은 dist 배포나 상주 runtime 갱신이 아니다.
* **승인된 8CPU 실제 압축의 새 실패를 진단으로 남겼다.** 4.8초 만에 legacy FTS 자동 재색인 경로에서 native panic이 났다. 이후 직접 읽기 전용 검증은109190행·4096차원·중복/고아0·durable103·두manifest유지·FTS3질의9/0/20정상을 확인했다. 논리15개는 그대로이고 물리25→27개/약4.7→6.6GiB로 증가했다. CPU 부족·시간 초과·압축 완료라고 해석하지 않았다.
* **GLG 지시로 실행을 andenken에 맡기고 실제 사본의 복구 후보를 검수했다.** 생성 자료에서도 같은 legacy 실패가 재현됐고, 승인된 사본1개에서 FTS만 명시적으로 재생성한 뒤 압축하면 논리15→1로 성공했다. 기존 벡터를 사용해 embedding API0이었다. 이 집은 실행자의 metadata 영수증·SHA·권한·사본삭제를 직접 확인했으며 실측은 구현자에게 귀속했다. 원본의 content tree와 두manifest는 불변이었다. 행·ID집합·차원을 확인한 것이지 사본의 전행text/vector 바이트 동일을 증명한 것은 아니다.
* **오늘의 성공과 미완료를 나눠 집에서 재개할 자리를 남겼다.** 사본의 물리 파일27→20과 달리 디스크 총량은6.996→8.429GB로 증가했다. 1000건 상한에 미도달한 질의1건160개의 반환 ID집합만 유지됐고 두1000건cap질의는 전체집합 보존으로 해석하지 않았다. 내부panic의 필수조건·공간증가원인·옛0.15runtime의새FTS호환은 미확정이다. 원본 수선·추가 압축·전체 임베딩·Oracle 작업은 하지 않고 #16은 OPEN으로 둔다. GLG가 양쪽 commit/push만 승인했으며 새tag·배포·야간예약은 없다. NEXT·담당자 문서와 정식 Entwurf 코디에게 확정 원인 수준·검증 한계·후속 안전 절차를 회수했다.

### 최종 종료와 공의 인계

* **양쪽 공개 릴리즈 뒤 [andenken#15](https://github.com/junghan0611/andenken/issues/15)를 업데이트하고 완료로 닫았다.** source v2026.10.15=`328b7f6`, 이 집 후속 v2026.10.15-finish.1=`ad854fd`의 공개 Release·도장을 확인했다. Claude와 종료 본문의 snapshot 시점·비용·수동 lock 회수·출처가 섞인 답·source 파일 존재·FTS 진단 상태를 보완하고 기존 본문은 역사로 보존했다. #16은 OPEN이다. 새0.40 probe의 panic 미재현을 원인 진단이나 #16 종결로 확대하지 않는다. GLG 지시대로 완료 근거·남은 제한·새 승인 경계를 전송했다. 첫 수신자085719가 연결 Claude 형제임을 회신해 정식 Entwurf durable 코디20261007T132839-b22677로 직접 정정 전송했고 이쪽 추가 실행을 멈췄다. 이 문단은 컷 이후 마감 기록이며 공개 태그를 이동하지 않는다.

## v2026.10.15-finish.1 — 세 기억축 Oracle 반영과 인계 영수증

### 전체 증분 운영과 Oracle 반영

* **세 기억축의 정상 증분과 Oracle 발행·검증을 완료했다.** 세션42파일·2,567청크, 가든41파일·166청크를 처리했고 오류0이었다. 최종 sessions109,190/md11,078/OpenClaw8,076행은 모두4096차원·중복0, 세션·가든 원문고아0이었다. Oracle 새 CLI에서도 같은 결과를 확인했다. 양쪽 코퍼스3,513파일 체크섬은 mismatch/missing/untracked모두0이었다. 전면 삭제·재구축은 하지 않았다.
* **OpenClaw의 최신성과 보존을 함께 확인했다.** mini·glg·bbot을 일반 증분으로 순차 갱신하고 재회수 시점 활성6봇의 clean을 확인했다. 직전 live 재확인3/3 unchanged 뒤 대체가 확인된18행만 백업·정리했으며 보관 대상880행은 유지했다. 압축도 실행했으나 physical data files15→16,168→304M여서 공간 감소라고 쓰지 않는다.
* **durable103행과 원문 연결이 실제 후속 운영에서도 살아 있음을 확인했다.** 양쪽 source-filter count103, B.1 추가 pending0이었다. Oracle의 승인된 원문 ±1 구간은 최초 JSON과 같았다. 새 live durable 대화를 추가 수집하거나 기본 excerpt ±3으로 범위를 넓히지 않았다.
* **0.40의 실제 운영 증거와 기존 런타임을 구별했다.** Andenken5944185가 push·Oracle 세팅됐고 새0.40프로세스에서 실제 pi-durable FTS 메타 질의는9/0/20건·primitive panic0이었다. legacy FTS·`_score` 투영 경고는 남았다. 기존 Oracle Pi의0.15메모리 캐시는 승인 없이 재시작하지 않았으므로 그 프로세스의 건강 인증은 아니다.
* **세션 압축은 미완료 후속으로 남겼다.** 앞선600s timeout 뒤 재시도하지 않아 sessions25 physical data files·4.7G다([andenken#16](https://github.com/junghan0611/andenken/issues/16)). 이 제한을 증분·발행 성공과 혼동하지 않는다. 세션·가든 provider 추정은 합계 약$0.01이며 실제 청구액이나 OpenClaw 자체 색인 비용 합계는 아니다.
* **운영 영수증을 기존 담당자 문서와 NEXT로 회수했다.** 원문·소비면 검수와 범위 사건의 기록은 이전 cut에 보존했고, 이번에는 세 축·Oracle·코퍼스와 남은 제한을 추가했다. 범위 사건 이후 metadata-only 공유를 유지하며 일부 검수자의 준수를 팀 전체 준수로 확대하지 않는다. #30은 PAUSED이며 `FACTORY.draft.md`는 건드리지 않았다.
* **Claude와 최종 마감 문서를 교차 검수했다.** 원문 없는 운영 영수증13개와 실제 문서·코드를 대조했고 새로운 구현 수선은 필요 없었다. 낡은 NEXT의 보류 상태와 후속 release 절 누락을 함께 바로잡았다. 이 cut은 [Andenken v2026.10.15](https://github.com/junghan0611/andenken/releases/tag/v2026.10.15)의 소비·운영 측 후속 영수증이며 기존 공개 태그를 이동하지 않는다. 최종 경량 회귀는 recap40/env-links3/release-extractor7·bash syntax·diffcheck PASS였다.

## v2026.10.15 — durable 대화를 형제의 기억과 원문으로

### durable 대화 — 공유 기억과 동등한 형제의 원문 열람

* **andenken#15의 목적을 두 갈래로 고정했다.** 귀중한 대화, 특히 GLG의 말을 임베딩에 담는 것과 동등한 형제들이 원문·주변 맥락을 직접 읽는 것이다. 코디가 상위 존재라서가 아니라 GLG의 시간이 한정돼 먼저 대화가 모이는 자리이기 때문이다. 구현은 andenken, 요구·소비면·독립 검수는 이 집이 맡고 Entwurf 기능은 추가하지 않았다.
* **semantic-memory·session-recap·memory-sync와 AGENTS를 명시적 snapshot source 계약으로 맞췄다.** `pi-durable` source 필터와 공통 excerpt dispatch, submissionId/entryId 구분, 창 밖 answeredInputs 링크, fork·시각·origin 추론의 한계를 설명한다. SQLite를 JSONL recap에 넘기지 않는다. 자동 live gather는 없으며 승인된 닫힌 사본의 admit/index와 기존 행의 global publish를 구별한다. 공통 owner-token writer lock과 exit75, 남아 있는 sync-only flock, 이미 로드된 옛 Pi 코드의 운영 한계도 구분했다. `pi-durable/README`에는 비-TUI input의 namespaced requestId 생산 규칙을 소비자 계약으로 적었으며 SDK의 작성자 인증 보장이라고 주장하지 않는다.
* **새 Opus와 실제 소비자 관점에서 교차 검수했다.** 다중 model 메시지 누락, 답변 연결, alias 변경의 중복 임베딩, 공유 writer, reset/cleanup 체크포인트 영구 누락, JSON stdout, 원문 발췌의 연결·실행 명령을 찾아 구현자와 보완했다. 10-15 최종 API-0 직접 재실행(#2030, exit0/21s)은 reader87/plan34/source82/lock26/publish7·type fence·root tsc·bash syntax·diffcheck PASS, 합성 alias 재현은 25행 유지/추가 임베딩0/명명 거부였다. 이것은 실제 검색 품질이나 전체 대화 수집 PASS가 아니다.
* **발행의 거짓 성공과 삭제 중단의 누락 창을 닫았다.** Opus의 네트워크 없는 production-function stub에서 기존 rsync 실패가 뒤의 성공으로 가려지는 것을 실측했다. Andenken이 단계별 명시 실패 전파와 후속 중단을 보완했다. CLI·Pi reset, orphan cleanup, rebuild는 체크포인트를 먼저 무효화하고 행을 삭제한다. 최종 Opus는 두 수선을 수용했고, 이 집도 실패 주입·재처리·발행7건을 직접 재실행했다. 실제 Oracle 발행을 이 합성 gate만으로 PASS라고 하지는 않는다.
* **승인된 실제 한 구간의 원문 맥락을 확인했다.** 이 집과 독립 Opus가 같은 비공개 closed-snapshot JSON 구간에서 GLG 원문과 코디 해석을 구별하고 두 목적을 복원했다. 이 집과 독립 Opus의 원문 판독은 승인 구간으로 한정했다. 별도로 andenken 코디가 검색 결과 파일을 열며 지정 구간 밖 스니펫3개를 읽은 범위 이탈이 보고됐다. 추가 DB 개방·공개 전송은 없었고 GLG에게 고지했다. 텍스트가 없는 metadata-only 공유 영수증으로 분리하고 추가 열람을 중단했다. 임의 폴더에서 절대경로 reader/census/plan 호출도 확인했다. 원문은 공개 릴리즈에 싣지 않는다.
* **승인 사본 한 건을 실제 코퍼스로 회수하고 B.1 증분 색인을 실행했다.** 103행, provider 통계 2 calls·추정22,647 tokens·추정$0.00022647. 실제 청구 확정액은 아니다. 이후 verify는 4096d·107,656 unique rows(기존107,553+103), duplicate/orphan0이었다. ambiguous1·held1은 제외했고 snapshot 뒤 새 대화는 수집하지 않았다. 모든 durable의 수집 완료가 아니다. 전체 sessions·garden·OpenClaw 증분/Oracle 주기는 이 cut 다음 운영 단계다.
* **실제 source-filter 검색과 승인 원문 연결을 한 사례로 확인했다.** consumer 스킬의 의미 질의는 `pi-durable`만5건을 반환했고 답변 e1133이1위, GLG 원문 e1130이4위였다. canonical corpus의 e1129/1130/1133은 승인 JSON과 텍스트·origin·conversationId가 같았다. 기본 shared excerpt ±3은 승인 ±1보다 넓어 production에서 실행하지 않았으며 합성 dispatch gate와 실제 reader 검증을 구별한다. 첫 검색의 FTS arm에는 Rust 오류가 있었고 vector/substring 결과는 반환됐다. `fallback:false`는 축 간 폴백 표시일 뿐 FTS 건강 증거가 아니다. 이 한 질의를 전체 검색 품질 인증으로 확대하지 않는다. **알려진 제한:** FTS Rust 오류는 미해결이다. 정상 fragment 압축도600s 내 끝나지 않아 중단했으며, 이후 verify는 동일107,656행·4096d·중복고아0/23fragments4.7G였다. 사라진 소유자·writer0 확인 뒤 stale lock만 운영자가 제거했다. 압축 완료나 전체 hybrid 검색 건강을 주장하지 않으며 재임베딩·벤더 패치로 범위를 늘리지 않았다.
* **SQLite 후속을 현재 구현과 분리했다.** [agent-config#29 댓글](https://github.com/junghan0611/agent-config/issues/29#issuecomment-6184229377)에 안정적 인용 키·origin/시간 구간 읽기의 제안을 남겼다. 토픽 UI, 자동 snapshot, 상시 맥락 주입, recap SQL 리더를 이번 범위에 얹지 않았다. #30은 기존 연구자·자료를 보존한 채 PAUSED다.

### 세션을 실제로 찾는 소비면

* **HOME 밖·심볼릭 링크 프로젝트의 세션을 찾고 각 세션 자신의 cwd로 판독했다.** `ab9164a`·`bf01eec`. 다른 선택 세션이나 같은 인코딩 디렉터리의 cwd를 빌려 프로젝트를 추정하지 않는다. 기존 skip-before-size·HOME 이름 계약을 유지했다. 10-15 직접 재실행: session-recap 40 tests PASS.
* **Pi 개별 링크를 환경 검사 집계에 포함했다.** `f0ecb97`. 표시 집계만 수정했고 10-15 격리 HOME 회귀 3 tests PASS.
* **GitHub 문단을 한 줄로 쓰도록 맞추고 이슈판을 정리했다.** `a6459bb`·`3de8161`·`9642bcd`. 닫힌 수선·퇴역 제안과 열린 다음 손을 구별했다.

### 이번 cut의 소비자 회귀

* 최종 직접 회귀 #2205 exit0/31s: recap40·env-links3·native durable44/44(skip0)·peek115·release extractor7·bash syntax·diffcheck PASS. 이번 검수에서 운영 설치·재시작은 하지 않았다.

### 하네스 관측과 호출 명부

* **OpenRig를 관측 대상으로 기록했다.** `7312240`. `OPENRIG.md`와 pi-durable의 외부 시선을 추가했다. 소스 관찰이지 채택·설치·벤치마크 판정이 아니며 garden-id 주소와 보이는 하네스라는 운영 기준을 보존했다.
* **OMP의 사용 부담과 DeepSeek 키 부재를 반영했다.** `bfff511`. 내부 위임/웹 세션 뷰의 장황함·토큰 부담은 GLG 경험이지 정량 비교가 아니다. DeepSeek 호출 명부·OMP 프로필을 퇴역했고 다른 운영 설정은 바꾸지 않았다.

## v2026.10.14 — Entwurf 0.36 출하, BG 도구 결과를 SDK 1.2 `output`으로

### 0.36 — 툴 결과의 채널이 바뀌었다

* **background 도구 결과를 SDK 1.2 `output`으로 돌려준다.** `2fe2662`. pi-durable 1.2.0에서 모델에게 가는 채널은 `ToolExecutionResult.output`이고 선택 필드다(`dist/harness/types.d.ts:106` 읽음). 비어 있으면 `api.output()`으로 쌓은 텍스트가 대신 쓰이는데(`tool.js:395`), 우리 도구는 그 텍스트를 쌓지 않는다. 그래서 `content`만 돌려준 결과가 모델에게 `[]`로 닿았다. `text()`가 `output`을 돌려주도록 고쳤다. report 제출 `{ type: "input", content }`와 일반 Pi/MCP `content`는 다른 계약이라 그대로 두었다. dual ABI나 `content` fallback은 없다. 그래서 이 모듈은 1.2 전용이고 Entwurf 0.36.0 이상이 필요하다.
* **고치기 전후를 같은 파일로 쟀다(API-0, `env -i`, 합성 HOME/TMPDIR).** 1.2 위에서 옛 `content`로는 29/44였다. background 11건은 빈 tool result `''`를 봤고, ingress 4건은 `onFailed` 부재로 실패했다. 고친 뒤 44/44였다(10-13, 미커밋 #141 작업트리). 10-14에는 출하된 clean checkout `9f33dd1`(`v0.36.0-1`; 태그 뒤 커밋은 Herdr 파일만)에서 다시 **44/44, skip 0**이었다. ingress stub의 `onFailed`는 test seam 정렬이며, 출하본 `bootstrap.mjs:347`과 맞는다.
* **GLG 수동 재시작 뒤 범위가 정해진 실사용을 관찰했다.** 코디네이터의 durable 세션이 부른 BG #17099의 시작 텍스트와 자동 완료 보고(exited 0, marker 포함)가 모델 컨텍스트에 도착했다. 세 형제의 nonce 왕복도 확인됐다. 코디네이터 receipt를 상속한 scoped PASS이며, 일반 Pi나 native Codex LIVE, FULL이 아니다.
* **일반 Pi 호스트를 1.2.0으로 맞췄다(10-13, 코디네이터 승인).** PATH의 `pi`는 1.1.0이었고, Entwurf host 범위 `>=1.2.0 <1.3` 밖이었다. nix pnpm 11.20.0으로 `pnpm add -g @earendil-works/pi-coding-agent@1.2.0`을 실행했다. pi 실행, `pi update`, setup은 하지 않았다.
* **현재 좌표 문서를 0.36.0/1.2.0으로 정렬했다.** `cea0d18`. README·AGENTS·ENV-SETUP·PI·harness-bench·모듈 README를 고쳤다. `PI-DURABLE.md`에는 10-13·10-14 절을 더했다. 10-14 절은 태그 `v0.36.0`=`daf8cab`, 그 커밋의 `ci` success, npm latest 0.36.0과 1.2.0 의존성 9개를 직접 읽은 기록이다.

### 지난 태그 이후

* **장수 durable 시민을 찾는다.** `294d6be`. `entwurf-peek situation --durable`은 모든 리포의 durable을 기본 since/limit 없이 보여 준다. 활동 시각은 max(db, wal) 관측 mtime이고, 역할이나 online은 추정하지 않는다(115 checks PASS). 오래된 시민의 online 사실은 Entwurf peers의 최신 32행 관측 경계에 막혀 OPEN으로 남는다.
* **기억 사용 품질 #30의 준비자료를 보존하고 레인을 멈췄다.** `b602d77`. GLG가 다음에 후보와 자료 접근 범위를 정할 때 재개한다.
* **Hashline 시험을 장기관찰로 내렸다.** `26aa736`. GLG 판정에 따라, 지금 근거로는 도입하거나 포트하지 않고 Pi 버전업을 기다린다.

### 이 snapshot의 검증과 운영 경계

* 이번 cut에서 직접 돌린 회귀: native 소비자 **44/44, skip 0**(0.36.0 checkout), entwurf-peek **115 checks/0 failed**, release extractor **7 OK**, `git diff --check`.
* 이 release는 agent-config의 **CalVer 문서/소비자 snapshot**이다. Entwurf 0.36.0의 whole qualification, native Codex 범위, exact CI는 그 릴리스의 영수증이며 여기서 다시 돌리지 않았다. npm 설치본 0.36.0 실행(이 호스트의 `entwurf`는 checkout을 가리킨다), vendor 모델 턴, TUI, 재시작은 하지 않았다.

## v2026.10.12 — Entwurf 0.35 소비면 정렬, 상주하는 형제에게 드라이버를

### 0.35 — 작업대·드라이버·형제의 자리를 맞췄다

* **현재 안내를 Entwurf0.35.0/Pi1.1 공급과 별도 Herdr035 snapshot으로 맞췄다.** README·AGENTS·ENV-SETUP·native README·harness-bench가 같은 계약을 가리킨다. Entwurf는 하네스가 아니라 garden-id 주소·공식 배달·보이는 생명주기의 드라이버이며, agent-config는 소비자/스킬 SSOT/시험소다. Herdr plugin은 npm core0.35.0을 잠그지만 여전히 pi/Claude Code만 활성화·새 탭 호출하고 PATH bins를 공급하지 않는다. durable Herdr-target 지원으로 확대하지 않았다.
* **새 데모의 의미와 증거 범위를 함께 남겼다.** 0.12 hard cut 이후 renewed whole-Herdr GIF는 ordinary Pi↔native Claude Code의 callback→task→native Bash→reply다. 독립 시민의 협업이지 parent/subagent 계층이 아니다. GLG의 [공개 사용기](https://wikidocs.net/blog/@junghanacs/33151/)가 말한 편안함·사람 판단의 bottleneck을 그대로 존중하고, 아직 평가하지 않은 기억 품질이나 속도 우위로 바꾸지 않았다. 원본/새 LIVE take/private raw의 구별과 별도 source-specific receipts는 [PI-DURABLE](https://github.com/junghan0611/agent-config/blob/v2026.10.12/PI-DURABLE.md)·[HERDR](https://github.com/junghan0611/agent-config/blob/v2026.10.12/HERDR.md)의10-12 절에 보존했다.
* **공급 바이트를 직접 대조했다.** npm latest0.35.0, archive11,083,782B/SHA256 `82ae9ab99b799c987fe0dac4bb76fc406afe42088a128a131af4d69a97592e71`; 재계산 sha512=registry integrity=Herdr npm lock. runtime/TUI/bootstrap/resolver4/4는0.34 tag·P6 공급·현재 checkout과 byte-equal, SDK9개는 exact1.1.0이고 원4consumer SHA는 유지됐다. 이는 source/supply binding이며 새 installed035 TUI/vendor/recovery 검수가 아니다.
* **출하와 전체 qualification을 섞지 않았다.** [core035](https://github.com/junghan0611/entwurf/releases/tag/v0.35.0)와 [별도 plugin035](https://github.com/junghan0611/entwurf/releases/tag/v2026.10.12-herdr.0.35.0)의 공개 checkpoint를 읽었다. Four-job CI·artifact Docker·plugin public-main install journey는 각 영수증의 범위다. Whole940 BODY와 native Codex LIVE는 owner가 이번 cut만 미룬 미측정 예외이며 PASS/상시 면제가 아니다. #137의 certified untouched TOML find span에 따른 BODY SKIP도 whole qualification PASS가 아니다. 이 집은 공급 gate·demo·설치를 재실행하지 않았다.

### 지난 태그 이후 — native BG 소비자를 닫았다

* **env-first native background-bash aggregate를 커밋·푸시했다.** `1db8b76`의 `pi-durable/index.mjs`가 env를 먼저 평가하고 두 BG 도구와 conversation-owned task를 공급한다. Intent-before-spawn, unsafe shell no-replay/interrupted, stable native follow-up을 사용하며 SDK 설치·classic ExtensionAPI shim·별도 renderer/manager를 만들지 않았다. Supplier의0.34 native badge는 Tasks 패널을 감춰도 지속하고, terminal count0를 OS 종료 보증으로 쓰지 않는다. Late output·joined escalation·interrupted log retention·UTF-8 bounds 수선과 10-08 affected14/14+missing-checkout2/2, 10-09 actual installed P6/8 faux rounds의 **각기 다른** 증거 범위는 native README/PI-DURABLE에 남겼다.
* **pdc-only 전환과 실제 재개를 확인했다.** 10-09 GLG 승인으로 local pdc에 index를 붙였고, 재시작 보고 뒤 두 도구 노출·actual check의 `No background tasks.`를 확인했다. 다른 live helper는 바꾸지 않았다. Closing handoff `16e323d`와 remote `d9ada4f`의10-11 화면 판독/10-12 기억축 기록을 3-way 비교로 함께 보존했다. Generation task record ID를 턴 수/내부 subagent 수로 오독하지 않으며, 느린 턴 원인·paired timing은 미측정이다.
* **릴리즈 노트 추출기의 줄바꿈을 고쳤다.** `8210772`는 추출 때만 wrapped paragraph/list continuation을 접고, source CHANGELOG·fences·blank lines·명시 hard break를 보존한다. 공백 외 텍스트 변화는 거부하며 API-0 회귀7개가 있다. 이 snapshot의 GitHub Release에도 같은 추출기를 사용한다.

### 낡은 현재표와 NEXT 갈무리

* **ACP permission·config 소유권 안내를 바로잡았다.** 현재 source overlay는 이미 bypassPermissions였다. README의 ‘default/should be bypass’ 현재표를 수선하고, native operator-wide key와 isolated ACP authority는 분리했다. Warning key skipDangerousModePermissionPrompt는 source에서 이미 RETIRED/operator-owned였으므로 옛 ‘미해결’ 현재표도 수선했다(두 host의 live 설정은 재측정 안 함). Codex/Antigravity MCP/settings는 Entwurf 소유임을 맞췄다. Tracked skills와 이름 집합도47=47, 양쪽 차집합0으로 확인했다.
* **전역 안전 훅과 Husky의 합성 경계를 설명했다.** Local core.hooksPath가 global을 덮는 문제와 기존 scanner→delegate 경로를 AGENTS/git-hooks README에 명시했다. 현재 Entwurf checkout은 global을 상속하고 prepare는 Husky 대신 bridge build만 호출한다. Private loose 예외의 낡은 ‘두 리포’ 문구도 실제 `_scan.sh`의 명시6개에 맞췄다. Hook/config를 이번에 변경하거나 우회하지 않았다.
* **닫힌 NEXT25/줄바꿈 작업/기억축 판독을 이 절로 승격했다.** 완료한 소비자 preview/STOP·공급 대기를 현행 지시에서 제거했다. 10-08/10-12 기억축 기록은 `9198c05`/`d9ada4f`의 영수증이며 이번 cut의 새 임베딩 실행은 아니다. 진행 중인 Q1–Q7·근거 적합성·압축 관측·하네스 대장 과소보고 등 열린 다음 손은 NEXT에 남겼다. 옛 dated 관측과 이전 CHANGELOG는 재작성하지 않았다.

### 기억축 — 닫힌 판독점과 열린 효용 질문

* **10-08→10-12 기록:** sessions104,141→106,106·md11,002→11,051·OpenClaw6,951→7,510. 세 축 local/Oracle verify·발행 완료가 기록됐고10-12 md orphan0, prune47건(전부sup✓), backup/undo `andenken/data/openclaw-prune/2026-10-11T23-44-14-200Z-20261011T234307Z-1497542-1001b6/`다. 10-12 bbot/glg/mini dirty는 오라클 증분 index(`--force` 없음) 후 재수확으로 정상화됐지만 원인은 미측정이다. 10-08 bbot 크론 부모 분류 패치는OpenClaw9.8 한정이므로 upgrade 때 상류 수정/회수 확인이 남는다. 대표 질의 적중·응답시간도 아직 안 쟀다.

### 이 snapshot의 검증과 운영 경계

* 직접 registry/manifest/core4/consumer SHA 비교,47 skills 이름집합·local Markdown 링크 확인, diff check. 10-12 API-0 회귀는 native 소비자 **44/44 PASS, skip0**·entwurf-peek **81 checks/0 failed**·release extractor **7/7 PASS**, `bash -n run.sh`·diff check 통과(자동 background receipt1496, exit0/43s). 소유 합성 HOME/SQLite·offline faux 실행이며 새 installed035/vendor/physical TTY/whole supplier qualification 검수가 아니다.
* 이 release는 agent-config의 **CalVer 문서/소비자 snapshot**이다. Entwurf core/plugin npm 재출하·새 runtime 설치·셸 변경·live DB 조회·임베딩·새 형제/모델 실험을 실행하지 않았다. API-0 fixture와10-09 P6는 supplier035의 whole qualification을 대신하지 않는다.

## v2026.10.8 — entwurf 0.32.0 기념, durable 접점의 레퍼런스 소비자

### pi-durable — 접점은 entwurf, 이 집의 정책은 agent-config

* **Entwurf 0.32.0의 `--native-module`을 실제 소비하는 env/hide 레퍼런스를 만들었다.** `pi-durable/env.mjs`가 ESM top-level에서 TUI/runtime·provider 생성 전에 초기화하고 native `{ name: "agent-config-env" }`를 내보낸다. 홈 `~/.env.local`만 읽고 기존값·명시적 빈 값·주소/정체성·cwd를 보존한다. 상속된 `OPENROUTER_API_KEY`·`HF_TOKEN`·`GROQ_API_KEY`·`GEMINI_API_KEY`는 지우고 파일에서도 재주입하지 않는다. 필요한 스킬의 직접 파일 읽기는 그대로다. ordinary Pi 확장 둘은 바꾸지 않았고 SDK 공급·ExtensionAPI 호환층·shell 실행·fresh-call 전파를 추가하지 않았다. [레퍼런스와 실행 계약](https://github.com/junghan0611/agent-config/blob/v2026.10.8/pi-durable/README.md).
* **첫 실제 기동 실패를 감추지 않고 Pi와 같은 읽기로 수선했다.** 합성 검증을 통과했던 엄격 파서가 재개 시 실제 홈 파일의 shell `case` 줄을 거부했다. GLG 승인으로 대입 추출 정책을 `env-loader.ts`에 맞췄다: 비대입 줄 skip, 값은 literal, `$HOME`·선두 `~/`만 전개, 같은 key는 뒤 대입 우선, 비식별자 key만 의도적으로 제외. `case`/`if` 분기는 평가하지 않는다. 살아 있는 Pi 파서와 식별자 key 24개 비교·수선 변이 5개 RED 영수증을 보존했다. 운영 routing의 정답이라고 승격하지 않는다.
* **실제 홈 파일 import와 같은 garden-id 재개를 확인했다.** 값·원문을 출력하지 않는 격리 read-only import가 성공했고 identity·cwd·파일 메타데이터는 불변이었다. GLG가 `--continue --native-module`로 garden `20261007T104525-12d0ca`를 다시 열어 이전 대화를 이어갔다. native argv와 bash 도구 자식의 숨김 4키 부재를 측정했다. bridge 자식의 전체 env·각 주입 값의 운영 의미·crash survival·exactly-once는 이 영수증의 범위 밖이다. [실패·복구·실사용 영수증](https://github.com/junghan0611/agent-config/blob/v2026.10.8/PI-DURABLE.md).
* **거짓 green을 막는 API-0 게이트를 붙였다.** `./run.sh test:pi-durable-env`는 단위/자식 프로세스·Entwurf bootstrap seam(new/continue)·오프라인 실제 `ModelRuntime`을 분리해 검증한다. built Entwurf checkout가 없으면 `entwurf-checkout-missing`과 exit 1이다; 성공 skip이 아니다. 체크아웃 없는 단위 전용 명령도 문서화했다.

### 현재 문서 — 0.32.0 공급·실행 계약

* **README·AGENTS·ENV-SETUP·PI-DURABLE·harness-bench를 현재 계약으로 맞췄다.** Entwurf 패키지의 emitted app carrier + exact Pi 1.0.4 SDK, 퇴역한 고정-XDG source runtime(no fallback), D2 배달 경계, native contact 6개, 매 기동마다 명시하는 모듈을 설명했다. 0.30/0.31·D0·source-only였던 날짜별 관측은 역사로 보존했다. 이 집의 태그는 CalVer이며 `0.32.0`은 Entwurf 버전이다; 런타임 설치나 패키지 배포를 여기서 수행한 것이 아니다.
* **`pdt`/`pds`/`pdc` 셸 예제를 레퍼런스에 포함했다.** medium/high는 모델의 thinking suffix이고, `pdt`에도 모듈을 붙여 effort 변경이 환경 정책을 바꾸지 않게 했다. `pdc`는 현재 cwd의 최신 저장 세션을 재개하는 명령이지 garden-id picker가 아니다. `--continue`에 module은 허용되지만 fresh-only provider/model/width/bootstrap은 거부된다. shell helper 3개를 합성 HOME·stub `entwurf`로 문법·실제 argv·공백 quoting 검증했다. live 셸 설정은 수정하지 않았고 두-Ctrl+C 과거 관측을 현재 exit 보증으로 복사하지 않았다.

### 지난 태그 이후 — 독립 하네스 대우와 열린 다음 손

* **pi-durable을 여덟 번째 harness-bench 주체로 분리했다.** `PI-DURABLE.md`·README 명부·`harness-bench`에 독립 하네스로 앉혔다. 기능이 아니라 한 garden id가 장기간 한 대화를 쥐는 생명주기를 본다. `entwurf-peek`의 enum 미러 누락으로 durable record가 버려지던 결함과 SQLite 시민을 「첫 turn 전」으로 부르던 결함을 수선했다. DB는 열지 않고 경로 계산·stat만 사용한다. `dm`·`command-recall`의 소비면 경계도 맞췄다. (`5c3d67c`, `c3f8dfb`)
* **10-06 첫 레인 사건의 원인을 하네스가 아니라 작업 프로토콜로 좁혔다.** private clone/report에 머물고 원본에 착지하지 않는 습관은 durable 시민보다 앞섰고 레인 핸드오프가 그 경계를 집행하고 있었다. 모델/동사 탓이라는 후보는 당시 영수증으로 기각했다. 장수 프로세스의 새 계약 전달·모델 관측면은 별도 질문으로 남겼다. 이력은 `PI-DURABLE.md`에 보존했다. (`a834380`)
* **기억축은 완료로 오독하지 않게 남겨 두었다.** 10-06 두 번째 월간 판독을 기록했고 bbot dirty hold는 NEXT 좌표 15에 남겼다. durable 세션 source는 andenken#15 Q1–Q7 판정·착지 뒤 소비한다(좌표 22); 이 릴리즈에서 live DB·임베딩을 건드리지 않았다. 좌표 24와 23의 닫힌 일은 CHANGELOG로 승격하고, 23의 prompt/mtime/모델 후속 관측 및 다른 진행 좌표는 NEXT에 보존했다. (`293e021`, `5d3b059`)

### 검증 — 2026-10-08, thinkpad

* `./run.sh test:pi-durable-env`: **15/15 pass, 0 fail, 0 skip**, exit 0; 의도적으로 누락된 checkout는 이름 있는 exit 1. 합성 HOME·bootstrap seam·오프라인 SDK 범위이며 실 storage/citizen/model turn 검증으로 승격하지 않는다.
* `python3 skills/entwurf-peek/scripts/test-discovery.py`: **81 checks, 0 failed**. README 셸 helper 3개의 stub argv 검증, `bash -n run.sh`, `git diff --check` 통과. 실제 같은-id 재개 영수증은 별도 증거다.

## v2026.10.3 — entwurf 0.30.0 기념, 압축은 Pi에게 돌려줬다

### Pi — 빌트인 압축과 tmux 화면

* **entwurf 0.30.0 퍼블리시 때문에 미뤘던 압축 전환을 실행했다.** GLG 결정으로 `pi-codex-compaction`을 지원 manifest와 Oracle 설치본에서 제거하고 모든 provider의 압축을 Pi 빌트인 평문 요약에 맡겼다. README·AGENTS·설정 레퍼런스와 패키지 로드 게이트를 함께 전환했다. Oracle 영수증 `1790970875467-bg01.log`: 제거 성공, `PASS: supported Pi packages load; built-in compaction boundary and recall seam hold`, exit 0(API/LLM 0). 재검증과 `f8a5815` 푸시도 통과했다. 기존 native 체크포인트 세션은 확장 없이 재개하지 않는다 — GLG가 Oracle Pi Codex를 모두 새 프로세스·새 세션으로 시작하기로 확인했다. 다른 기기 제거와 첫 빌트인 압축 시간·요약 관측은 NEXT 좌표 18에 남겼다. 빨라졌다는 주장은 하지 않는다.
* **tmux를 위한 `tuiMode: regular`를 공통 레퍼런스에 담았다.** Oracle live 설정과 GLG의 선택을 확인해 `pi/settings.json` `_common`에 추가했다. Pi 1.0 기본 fullscreen 대신 일반 화면을 쓰는 사용자 선택이며 하네스 결함 판정은 아니다. 기존 live 파일은 바꾸지 않았고 JSON 검증을 통과했다.
* **README의 현재 entwurf 버전을 0.30.0으로 갱신했다.** Codex·Antigravity native-push, tmux의 Codex fresh-call 및 Herdr의 pi/Claude Code 경계를 upstream README와 대조해 정정했다. 과거 릴리즈를 설명하는 0.17.2 기록은 보존했다.

### 스킬과 환경 — 지난 태그 이후 갈무리

* **Claude Bash의 direnv 연결을 opt-in으로 열었다.** 허용된 `.envrc`에 `# agent-env: direnv`가 있을 때만 SessionStart가 `CLAUDE_ENV_FILE`에 direnv export의 eval을 추가한다. 환경값 자체를 파일에 쓰지 않으며 표식 없는 프로젝트는 바뀌지 않는다. (`cb02d79`)
* **botlog 스킬을 119줄로 증류하고 이슈 연결을 추가했다.** (`9fbfebb`)
* **lifetract HA 문서를 실제 조회 계약에 맞췄다.** KST 자정·반개방 조회 창, `ha logbook`, `ha entities --domain`과 적용 가능한 플래그, env → pass → file 토큰 우선순위를 정정했다. (`7e34688`)
* **기억축 정화와 skill-audit 재검토를 NEXT 좌표 20·21로 세웠다.** 완료 선언이 아니라 다음 판의 책갈피이며 실행·판정 경계는 NEXT에 남아 있다. (`db3c895`)

## v2026.10.2 — pi 1.0과 durable을 우리 바닥의 다음 판으로 재기 시작했다

### harness-bench — `PI.md` 신설 (#27)

* **pi 1.0 + pi-durable을 harness-bench 과제로 세웠다.** entwurf 코디네이터가 GLG 결정을 전달했다 — *"pi-durable 이슈는 리서치 껀. 0.30.0은 ACP 기본기, 고도화는 agent-config 리서치 결과랑 합쳐서 방향을 잡겠다."* Fable이 코디네이터, Opus 형제가 조사, 결과는 `PI.md`와 agent-config#27에 쌓이고 entwurf에는 회신하지 않는다(0.30.0 집중). 다른 대문자 문서와 달리 「다른 하네스」가 아니라 **우리가 서 있는 바닥의 다음 판**을 본다. README harness-bench 표 일곱 번째 행.
* **1차 — v1.0.0 소스 읽기 (매트릭스 A–G 33행).** upstream `badlogic/pi-mono` `packages/durable` 153파일을 `/tmp/pi-v1` worktree에서 읽었다(원 클론 HEAD v0.99.1 불변, 미설치). 결론 셋: ① coding agent 1.0에는 배경 압축이 없다(`backgroundTokens` 0건) — 좌표 18의 5분 멈춤은 1.0 수용으로 풀리지 않고 레버는 여전히 압축 모델 확장. ② durable의 영속 inbox·`requestId` exactly-once는 pi 1.0 시민에게 닿지 않는다(coding agent는 durable 미의존, 큐는 `pi-agent-core` 메모리) — 경계 후보 「storage 안 = durable, storage 사이 = entwurf」. ③ goal·autopilot·decision-gate가 손으로 지은 이어가기·fork 상태·재시작 시계·결정 memo가 durable에서는 커널 원시(`onYield→continue`, `defineDoc fork`, `sleep(until)`, hook `memo`). 거울이지 포팅 계획이 아니다. Fable이 앵커 12개를 재측정해 전부 일치.
* **2차 — 자동화 검수 (모델 0, API 0).** 루트 디스크 98%라 `/dev/shm` tmpfs에서 돌렸다. durable vitest 851 pass / 2 fail(`/bin/bash` 하드코딩, NixOS 호스트 가정) · 예제 4개 rc=0(단언 0개). 거처 측정: `defineDoc fork` 3종(`initial`=없음·`current`=부모 현재·`asOf`=fork 시점)이 JSONL·SQLite reopen 뒤 생존하고 S-exp 문자열은 `doc-<id>.jsonl`에 사람이 읽는 그대로 남는다. pi 1.0 격리 설치에서 하우스 테스트 319 ok(0.99.2와 동일), 우리 확장 21개 로드·도구 노출 동일, 로더는 `@mariozechner/*` 별칭 유지 — **1.0 수용의 이 집 쪽 위험은 실행으로도 안 보인다.** codemode store는 호출 사이·재개 뒤 생존, 가지 밖 `null`; `structuredContent`는 세션 JSONL에 0건 — 구조는 1.0에서도 경계에서 텍스트로 눌린다. CHANGELOG 접점 둘: fullscreen 기본, codemode `models.generateImages()`→OpenRouter 길(codemode는 기본 꺼짐). 실 모델이 필요한 것(압축 시간·요약 품질·consult 적합성·GLG 개입 홉)은 「자동화로는 더 못 재는 것」으로 남겼다.
* **「한 통」 — entwurf#88·prime-agent·durable을 한 지도에.** GLG: *"lisp 연결하는 것 목표에 대해서, 그게 한 통으로 정리돼야 해."* 다섯 자리(표현·거처·계산·전달·사람 admission)로 보면 #88 = 표현+전달, prime-agent = 계산(REPL 언어, R2), durable = 거처(R3 기질 후보). 10-01 llmlog `20261001T070752`의 「durable 관련성은 추측」을 「거처 층에서 읽음, 표현·전달 층 무관」으로 좁혔다. 2차에서 거처 후보가 둘로 늘었다 — 1.0 codemode store(이미 있음) vs durable(타입 문서·fork 정책·원자 commit). 순서는 불변: 비-eval form 한 장 왕복(§8)이 먼저, durable 거처 측정은 그 뒤. `PRIME.md`에 연결 절.
* **entwurf#88을 닫고 #27을 이 주제의 최신 좌표로 잡았다.** GLG: *"prime agent 보다 pi 버전업과 durable, codemode 등을 따라가야 하는 게 더 급해졌어."* #88의 원문 시간축·Phase A/B/C·선행 계보·댓글 6건은 보존된 기록이다.
* **발견한 이 집 검증면 결함 1건(미수선, GLG 판정).** load 스모크 2개가 npm 배치에서 pi-ai를 못 찾으면 `{skip}` → rc=0 → `run.sh` `&&` 체인에서 통과로 읽힌다(`pi-extensions/tests/decision-gate.load.test.ts:49-53`).

### 압축 전략 (좌표 18)

* **Pi 압축을 codex native에서 빌트인으로 전환하기로 했다 — entwurf 릴리즈 뒤, 코디네이터 `/new` 때.** gpt-6.1-sol 코디네이터에서 `pi-codex-compaction` 압축이 216–383초(이전 모델 31–163초, 컨텍스트·thinking 동일). native 압축 세션을 확장 없이 재개하면 맥락을 잃으므로 옛 세션은 이어가지 않는다. 빌트인도 세션 모델·thinking으로 요약하므로 빨라진다는 보장은 없고, 확실한 소득은 사람이 읽는 평문 요약이다. llmlog `20261001T075945`.

### Cloudflare

* **wrangler 로그인을 다루고 OAuth의 기기 구분을 없앴다.** (`36085ab`)

## v2026.9.30 — 침묵은 방아쇠일 뿐이고, Cloudflare는 공식 손에 넘긴다

### autopilot · goal (pi 익스텐션)

* **`autopilot` — 침묵은 방아쇠이지 허가가 아니다.** `/autopilot on [10m 20m]`로 무장한 조정자 세션에서 턴이 `waiting_for(kind:"glg")`로 끝나면 시계가 돈다: 10분 침묵 → DM 한 통, 20분 더 → decision-gate consult 한 번, 이어서 DM #2와 잠정 판정 패널. 실행은 0이다 — `tool_call` 훅이 없고 모든 메시지가 `triggerTurn:false`다. 「진행」에 필요한 권한 경계 모델은 GLG 판정으로 남겼다. `./run.sh demo:autopilot`이 스텁 consult와 `dm.sh --dry-run`으로 한 바퀴를 보여준다(텔레그램 0, 임베딩 0). (`2fe8e65`)
* **off면 보이지도 않는다.** `/autopilot off`·트리 이동·세션 경계가 질문 시계와 `waiting_for` 도구 노출을 함께 접는다. consult 기본값은 Codex 구독 Sol medium이고 Copilot은 후보에서 뺐다. 숨김은 UX이지 권한 경계가 아니다 — off에서도 실행 함수가 DM·기록을 거절한다. (`0ddf8cb`)
* **실물 한 판이 판단의 공백을 보였다 (2026-09-29).** 타이머·DM·consult 경로는 실물로 돌았다. 그러나 잠정 답이 인용한 두 세션은 이 질문을 지지하지 않았다 — 하나는 어시스턴트가 쓴 시험 대본이었고, 하나는 다른 주제의 발화였다. 「인용 ID 해소 ≠ 질문을 지지함」의 판정 계약은 NEXT 좌표 17로 남겼고, 자동 재개는 없다.
* **`goal` 도구는 목표 상태를 따른다.** 목표가 없으면 `get_goal`·`update_goal`을 둘 다 숨기고, active면 둘 다, 비활성(paused/blocked/complete)이면 읽기만 보인다. `update_goal` 실행도 active에서만 받아서, 비활성 목표의 재상태변경과 blocked 재호출 consult 에지를 막았다. 격리 Pi RPC 13/13. (`1149a1a`)

### Cloudflare 스킬

* **자체 `cf`를 걷어내고 공식 `cf`·wrangler에 넘겼다.** PATH의 `cf`가 공식 CLI(1.0.0-beta.5)가 되면서, 스킬이 `cf dns ls`처럼 설명하던 옛 동사를 에이전트가 공식 cf에 칠 위험이 생겼다(nixos-config 담당자 지적). 옛 동사는 전부 공식 cf에 있었다 — DNS·터널·리다이렉트·Access를 실측으로 대응시켰고, `cf cli search`가 리다이렉트 질의에 1순위로 준 `cf rules lists`는 오답이었다. 토큰은 호출마다 `CLOUDFLARE_API_TOKEN=$(<~/.cf-token-glg)`로 싣고 전역 export하지 않는다. www 301은 규칙 전체를 덮어쓰는 `phases update` 대신 끝에 덧붙이는 `rules create`로 간다. 남은 스크립트는 공식 도구에 대응물이 없는 `bin/cf-doctor`(토큰 커버리지, 읽기만) 하나다. SKILL.md는 영어로 다시 썼다. (`c3ac8ad`)
* **토큰 정책을 원문으로 읽었다.** 토큰은 자기 정책을 못 읽는다(`/user/tokens/<id>` → 9109). `cf auth login`(OAuth)으로 `cf user tokens get`을 부르면 읽힌다 — `cf-doctor`는 로그인이 있으면 그 목록을 찍는다. `glg-cloudflare`는 nixos-config#11의 필요분(DNS·DNSSEC, www 301, Worker 배포·custom domain·routes·Builds·로그, claw Access, analytics)을 다 갖고 있고 IP 조건이 없다. 400/403 probe로 쓰기 권한을 판정하려던 시도는 증거가 못 됐다 — 부여된 Tunnel Write도 400을 줬다.
* **고친 결함.** zone이 둘이 된 뒤(junghanacs.com, 09-29) 옛 `cf doctor`는 Zone:Read 줄 뒤에서 조용히 exit 1로 죽었다 — 서브셸 안 `die`를 `|| true`가 못 잡았고 stderr는 `/dev/null`로 갔다. 그리고 9109는 IP 필터만이 아니라 user 범위 엔드포인트의 권한 부족에서도 나온다.
* **발견.** 공식 `cf`는 cwd에 `.cloudflare/cache/`(계정 ID·이름)를 쓴다 — 사이트 리포는 gitignore해야 한다. `--dry-run`은 `-z <도메인>`을 해석하지 않은 채 URL에 찍는다. ThinkPad에서 토큰 없이 부른 `cf`는 GLG OAuth(사용자 전권)로 돈다.

### 스킬 · 문서

* **`evidence-closure` 스킬 — `subtract`의 짝.** 결함 신고는 입력이지 종결이 아니다. raw evidence → 깨진 계약 → 결정 카드 → 인간 결정 → primary·side-effect red → fix → 전체 green → 원 신고 조건 재검증까지 닫고, 이미 고쳐졌다는 결함은 옛 트리에서 red로 박는다. (`42dd495`)
* **`/recall`의 의미 검색 호출을 명시했다.** 네이티브 도구(`session_search`·`knowledge_search`)가 보이면 그것을, 안 보이면 `semantic-memory` 스킬의 직접 실행 예시를 쓴다 — command와 두 스킬에 같은 규칙을 적었다. (`6bd4d9a`)
* **`/recall` frontmatter 수선.** description의 맨 `: `를 YAML이 중첩 매핑으로 읽어, `~/.claude/commands`가 여기 걸린 모든 리포에서 Claude Code가 시작할 때마다 파싱 오류를 찍었다. (`ba8ee3e`)
* **`tag-release`: CHANGELOG 산문은 줄을 접지 않는다.** 릴리스 노트가 그 절을 그대로 복사하므로 열 맞춤 줄바꿈이 github.com에 그대로 보인다. (`1da7651`)
* **모델 명단.** 형제 호출 명단을 줄였고(`d2b0e1d`), 큐레이션 명단을 GPT-6로 옮겼고(`0723c97`), Sol 셀렉터를 `gpt-6.1-sol`로 바꾸며 낡은 OMP 프로필 둘(`deepseek-pro`·`terra`)을 지웠다(`b36be4e`).
* **기억축 운영 기록.** 2026-09-27 전체 동기화(sessions 95,789행 · md 10,938행 · OpenClaw 6,458행, 세 축 Oracle 검증)와 성장·효용 정기 판독 좌표를 NEXT에 남겼다. compact는 조각 수를 줄였지만 sessions 축의 디스크 절감은 확인되지 않았다. (`989cf87`)

### 안전벽 · 설정

* `workspace-mini`를 비공개 loose 리포로 등재하고 서사 git을 허용했다(`534b25b`, `ba3d131`). Claude Code가 계정 동기화 스킬을 `~/.claude/skills/synced/`에 쓰는데 그 링크가 이 리포 안에 떨어져서 gitignore했다(`e9e314e`).

### 닫힌 NEXT 좌표

* **16 — Autopilot 운행 로직·off/on·모델 경로 검수.** DM/consult/패널이 advisory-only임과 새 기본값, Pi 실물 도구 가시성 회귀를 확인했다. 판단 근거의 적합성과 재개 범위는 좌표 17로 남는다.

## v2026.9.21 — 이웃을 재고, 우리 숫자를 다시 센다

### 하네스 관측소

* **herdr 이웃 장르를 처음으로 세었다.** awesome-herdr 2089개 행 중 cross-agent
  주소·메시지 장르는 약 20개이고 **17개 섹션에 흩어져 있다** — 그 목록에는 이 장르의
  칸이 없다. entwurf가 "Multi-agent fleets and supervisors"에 앉은 것은 잘못 신청한
  것이 아니라 taxonomy에 방이 없어서다. 이웃 13종을 README/PROTOCOL/SPEC 수준으로 읽고
  D0–D12로 판정했다: herdr 배달을 아예 안 쓰는 것은 `pi-peer` 하나뿐이고 그 대가가 pi
  단일 하네스이며, `herdr-swarm`은 화면 스크래핑을 완료의 권위로 채택했고(우리가 자격
  밖으로 명시한 그것), 우리 플러그인의 `[[build]]`+`[[panes]]` 조합은 전례가 0개다.
  (`a81df7f`, `6ee2848`)
* **그리고 그 문서가 자기 판정 하나를 뒤집었다.** 아침에 "패인보다 오래 사는 주소를 가진
  이웃 0건"이라 적었는데, 근거가 README 앞 35줄이었다. `kelpie`가 영속 logical agent와
  pane-bound incarnation을 분리하고 `adopt`로 재결속한다 — 정확한 문장은 "유일하다"가
  아니라 **"무동작 복귀는 아직 우리 쪽"**이다. F5를 다시 재고 F6–F8을 더했다. (`a81df7f`)
* **렌즈 5 — 검증면.** 하네스를 본다는 것은 그 테스트까지 본다는 것이다. coverage 퍼센트를
  묻지 않는 세 질문(행동 옆의 테스트 · 게이트 코드 자신의 검증 · 문서↔코드 계약 게이트)과
  대문자 문서 둘이 섰다 — `UNCLEBOB.md`(판정선을 의도적으로 넘고 헤더가 그렇게 말한다) ·
  `XIRP.md`(이 기계가 돌릴 수 없는 유일한 대상, macOS 전용). (`1e41475`)
* **오류가 어디서 들어왔는가를 별도 축으로 기록한다.** 무엇을 철회했는지(E)와 **어느 단계에서
  틀렸는지**(F)는 다른 정보이고, 다음 편집자에게 쓸모 있는 것은 후자다. 두 건 모두 압축된
  문장에 파일 경로와 타임스탬프가 함께 실려 있어서 복구됐다. (`5a7faaa`)

### 문서 대장

* **스킬 숫자 규칙이 바뀌었다 — 상수 오프셋 금지.** 같은 문단이 09-18에 이중계산으로, 오늘은
  반대 방향으로 틀렸다: 총계가 48인데 tracked 46이었고, 공개 목록 밖으로 이름을 부른 둘은
  **이미 몇 달 전에 리포를 떠났다**(`voscli` `113e096` 2026-05-18, `incidentcli`는 git
  히스토리 자체가 없다). 이름 목록은 정확했고 그래서 총계가 살아남았다. 그러니 숫자가 아니라
  규칙을 고쳤다 — `N`은 tracked 목록이고 `ls -d skills/*/`는 쓰지 않는다(기계 전용 untracked
  심링크를 세어 이 워크스테이션에서 47을 낸다). **홀드아웃은 개별로 이름을 부르거나 없다.**
  (`4146167`)
* herdr 벤치 행을 재측정했다 — `herdr --version` 0.9.1인데 표는 0.9.0이었고, 플러그인이
  marketplace 카드를 갖게 된 사실을 더했다. (`4146167`)

### Fixed

* **`~/.gitconfig`가 커밋 신원을 덮어쓰면 경고한다.** home-manager 뒤에 읽히므로 남아 있는
  `user.email`이 `vars.gitEmail`에서 귀속을 훔친다. (`ff64d9d`)
* **bibcli — X·YouTube 메타데이터가 무의미하면 거절한다.** 플랫폼 안내문을 abstract로 남기지
  않는다. (`638e0c3`)
* **pi `recall` 패키지를 agent 디렉토리 기준으로 resolve한다.** (`f5b7ee8`)

### Changed

* **quota에서 Copilot 레일을 내렸다** — 사용 중단이라 수집하지 않는다. 스케줄도 함께 리셋.
  (`aabf11a`)

### 늦게 옮긴 닫힘 — NEXT 좌표 둘

* **좌표 8 · 예상 답안 게이트 (#24)** — `v2026.9.9-gate.1`(2026-09-09)에서 GLG 지시로 닫혔다.
  담당자·검수자 권고는 "lint 미연결이라 아직 닫지 말 것"이었고 GLG가 그 위에서 정했다. 넘어온
  둘은 NEXT의 NOW에 계속 산다.
* **좌표 11 · 판보기 — 이 집 몫이 라벨로 섰다** (2026-09-10). 미분류 0으로 마감했고
  `state:ready` 넷과 `ball:glg` 넷이 그 뒤를 잇는다. 상태는 문서가 아니라 이슈 라벨에 산다.

  두 좌표 모두 닫힌 날짜가 이 태그보다 앞선다 — 그날 CHANGELOG로 옮기지 않아 NEXT의 RAIL에
  남아 있던 것을 여기서 갈무리한다.

## v2026.9.16 — 기억축을 기다림 없이 데운다

### Added

* **Pi session-memory warm-on-demand.** Index-authority Pi가 session start와 native
  `session_search`에서만 detached local sessions sync를 요청한다. timer·cron·Oracle
  publish·검색 대기는 없고, 10분 debounce와 writer flock이 여러 프로젝트의 요청을 하나로
  합친다. 결과에는 manifest 기준 index time과 한 sync 뒤처질 수 있음을 함께 보인다.
  Claude Code 전사본도 같은 gathered corpus와 sessions index를 공유하므로, Pi가 깨운
  인덱스를 다음 검색에서 함께 받는다. (`5645fd2`)
* **`subtract` skill.** 바꿔 달라고 묻기 전에 vendor 원형을 먼저 읽는 손을 모든 harness에
  펼쳤다. (`6548399`)
* **Weekly punchout**과 device-specific agenda stamp filename을 더했다. (`65912b7`,
  `04dc5bf`)
* **Pi native Codex extension surface**와 native-compaction ordering regression을 세웠다.
  (`f2ee15f`, `1b3936c`)

### Changed

* **sorge board consumer surface**가 교차-filed 일을 포함해 담당자의 몫을 보이고,
  `house:` label이 이사가 아니라 덧셈임을 문서화했다. (`b5d8722`, `b5136df`, `8de8c01`)
* OMP/RobOMP·HERDR·harness-bench 관측과 설정을 현재 실행면에 맞췄고, 자동 role task
  agent는 껐다. (`ecf2a73`, `e0f0a89`, `cbb8e7f`, `6914286`, `aef35ea`, `8918eae`)
* Denote, BibTeX, OpenClaw search, quota, delivery research, tag chronology의 소비자
  문서를 실제 계약에 맞췄다. (`d850050`, `6eb9c2d`, `2e1a955`, `5ebe9dd`, `58b135a`,
  `8032575`, `cc52950`)

### Fixed

* Pi package check·session-recall tool ownership·Entwurf config ownership을 수선했고,
  goal은 사용자 command만 새 goal을 열게 했다. (`36049b7`, `ee79c55`, `1ea1726`)

## v2026.9.9-gate.1 — 게이트가 모델을 고르게 됐고, 실패도 영수증을 남긴다

게이트가 계약에서 **물건**이 됐고, 그 물건이 어느 모델로 캐는지를 GLG 가 잡는다.

`v2026.9.9` 는 시계·게이트·dm 셋을 각각 냈지만 서로 모르는 세 꼭짓점이었다. 이 컷이 변을
그었다 — tick 이 캐는 손을 이름으로 부르고(`47bc90d`), blocked 전이가 실제로 빠른 형제를
깨우고(`89f8809`), 그 형제가 **어느 레일에서 도는지를 사람이 정한다**. GLG 2026-09-09:
*"오프스가 돌다가 게이트는 terra 또는 luna로 잡아 놓고 답변 받게 한다든가. 개념상으로 모델을
다르게 가져가는거야."*

### Added

* **`pi-extensions/decision-gate.ts` — 담당자가 `blocked` 를 선언하면 빠른 형제가 대신 캔다**
  (`89f8809`). `update_goal(status:"blocked")` 전이 하나에만 발화하고(텍스트 휴리스틱 없음),
  **다른 모델**로 사이드 세션 한 턴을 돌려 GLG 의 기억축·시간축을 훑고, 결과를 같은 세션
  JSONL 의 커스텀 엔트리(`decision-gate-consult`) 하나로 남긴다. 본대화에 유입되지 않고,
  스스로 결정하지 않고, `queueContinuation` 근처에 가지 않는다. GLG 원문이 그 형태를 정했다 —
  *"main 유입이 아니라 그냥 사이드 jsonl 커스텀엔트리"*. 엔트리는 `digs[].hits` 와
  `answer.citedHitIds` 를 v0 부터 들고 있는데, 나중에 *"도움이 되었는가"* 를 소급 판정하려면
  질문+답변만으로는 안 되기 때문이다. `helpful` 은 이 확장이 **안 채운다**(#23 의 자기채점 금지).
* **모델 지정면 — `/decision-gate` 와 `DECISION_GATE_MODELS`.** 3층 우선순위: 세션 지정
  (`/decision-gate model openai-codex/gpt-5.6-luna`) → 환경변수(`~/.env.local`) → 기본 후보
  (codex-terra → copilot-terra → zai → xai, `MODELS.md` 레일 순서). provider 를 생략하면
  아무 레일이나 그 순서로 고른다(`/decision-gate model luna, terra`). 규칙 둘: **상주와 같은
  provider+id 는 건너뛴다**(그 레일을 아끼려고 만든 물건이 그 레일을 태우면 존재 이유가 없다),
  인증된 후보가 없으면 **fail-closed** — 상주 모델로 떨어지지 않는다. 정확한 이름이 맞으면
  부분일치는 아예 안 본다: 편의가 지정을 넓히면 그건 지정이 아니라 추측이다. 출처는 엔트리
  `modelSource` 에 남는다. 상태 패널은 `context` 핸들러로 걷혀 **모델에게 가지 않는다**
  (`heartbeat.ts:372` 선례).
* **`pi-extensions/tests/decision-gate.load.test.ts` — 스텁 없이 실물 pi 패키지로 여는 로드
  스모크.** 옆의 계약 테스트는 `@earendil-works/*` 를 스텁으로 바꿔치기해서 로직만 재는데,
  2026-09-09 실물 실패 셋(`noTools:"all"` 이 커스텀 툴까지 끔 · 확장 심링크 미해소 · 히트 id
  미해소)이 전부 그 틈에서 나왔다 — **계약은 통과하는데 물건이 안 돌았다.** 그래서 이 파일은
  `which pi` 에서 실제 패키지 트리를 되짚어 그 트리로 확장을 import 한다. pi 가 없으면
  **이유를 찍고 skip** 한다. bun 이 PATH 앞에 붙이는 `node_modules/.bin` 을 먼저 씻는데,
  안 씻으면 이 리포에 남아 있던 2026-03 판 `@mariozechner/pi-coding-agent` 를 집는다.
* **`skills/harness-bench` — 대문자 하네스 벤치의 상태면** (`7d8052e`). HERMES/OMP/OUROBOROS/
  HERDR/PRIME/YEGGE 를 세우고 각 하네스가 미는 **강점 하나**와 나중에 돌릴 것을 적는다.
  라이브 설치 없음. 후보이지 채택이 아니다.

### Changed

* **게이트가 `agent_end` 가 아니라 `agent_settled` 에서 돈다.** `agent_end` 확장 핸들러는
  에이전트 루프 **안에서** await 되고(설치본 pi 0.85.1 `dist/core/agent-session.js:474`),
  그 await 가 끝난 다음에야 pi 가 자동 재시도·압축·큐된 continuation 을 정한다(`:776-810`).
  거기 몇 분짜리 사이드 세션을 달면 **재시도 앞을 막고**, 재시도가 도는 실행에서는 한 턴에 두 번
  켜질 수 있었다. `agent_settled` 는 *"no automatic retry, compaction, or queued continuation
  will run"* 뒤에 정확히 한 번 온다(`dist/core/extensions/types.d.ts:559-562,926`) — "담당자
  턴이 blocked 로 끝났다"는 계약의 문자 그대로의 자리다. `agent_end` 는 마지막 assistant
  텍스트만 받아 두고 아무것도 결정하지 않는다.
* **캐는 예산이 코드에 있다.** dig 은 `spawnSync`(Node 이벤트 루프 전체를 세운다) 대신 비동기
  `spawn` 을 쓰고, dig 하나 60초 · consult 당 dig 24회(넘으면 프로세스를 **안 띄우고** 거절) ·
  consult 전체 8분 벽시계가 걸린다. 끊겨도 **그때까지 캔 것으로 엔트리를 쓴다.** 잘린 사실은
  엔트리 `budget{maxDigs,digsSpawned,digsRefused,deadlineMs,deadlineHit}` 에 남는다 — 조용히
  잘리면 그건 다시 *"밖에서 똑같이 보이는 침묵"* 이다. 상한은 **잘 돈 실물 판(dig 18회) 위에**
  잡았다: 상한이 성공 사례를 깎으면 그건 안전이 아니다.
* **`README.md` § Skills 의 살아 있는 숫자를 다시 셌다** — 47/45 → **48/46**, 빠져 있던
  `butlercli` 에 자리를 줬다(household). `AGENTS.md § Skills` 가 적어 둔 그대로, 숫자는 손으로
  고치지 않고 `ls -d skills/*/ | wc -l` 로 다시 유도했다.

### Fixed

* **dig 실패 사유가 배너에 먹혀 있었다.** oracle 의 `search-openclaw` 는 exit 4 로 끝나면서 진짜
  이유를 **stdout 에 구조화해서** 내놓고(`state=absent`, `authority=thinkpad`, `reason`, `next`),
  stderr 에는 npm 경고와 provider 배너만 남긴다. 앞 500자를 그대로 실으니 영수증에 배너만
  남았다. 이제 순서가 프로세스 오류 → stdout 의 구조화 설명 → 소음을 걷은 stderr 의 **끝** →
  종료코드다. 그 문장은 형제도 그대로 받으므로 *"openclaw 축은 이 기기에 없어서 못 봤다"* 를
  말할 수 있다 — 침묵을 증거로 쓰지 않는 자리가 이걸로 실제로 닫혔다.
* **실패한 consult 가 영수증 없이 사라졌고, 같은 전이가 다시 유료로 발화했다.** 엔트리는
  성공 뒤에만 쓰였는데 `findPendingBlocked` 는 그 엔트리 하나로 "이 전이는 이미 캤다"를
  판정한다. 그래서 deadline·프로바이더 오류·세션 생성 실패는 다음 `agent_settled` 에서
  **같은 blocked 전이를 처음부터 다시 캤고**, 세션당 3회 상한도 실패를 세지 않았다. 이제
  결과가 무엇이든 엔트리가 나가고 `outcome`(`ok`/`no-model`/`deadline`/`error`)과 사유를
  싣는다 — 캔 것도 함께. 교차검수(`openai-codex/gpt-5.6-terra`, 2026-09-09)가 잡았다.
* **dig 을 끊어도 손자가 살아남았다.** `semantic-memory` 는 래퍼 셸이 `npx tsx` 를 부르는
  모양이라 직계 pid 만 죽이면 트리가 남는다. 실측(이 CLI 로 직접): 자손 2개 중 직계 kill 은
  **생존 2**, 프로세스 그룹 kill 은 **생존 0**. `detached` + `process.kill(-pid)` 로 바꿨다 —
  60초·8분 상한이 실제로 서려면 그룹이어야 한다. 같은 검수가 지적했다.
* decision-gate 첫 실물이 잡은 결함 셋(`b2e40ce`): `noTools:"all"` 이 커스텀 툴까지 끄는 것 ·
  pi 가 확장 심링크를 안 푸는 것(`realpathSync`) · 100자짜리 히트 id 를 형제가 안 쓰고 파일명 속
  UUID 를 골라 적어 인용 고리가 끊기던 것(짧은 손잡이 `sessions#3`).

### 한계 — 고치지 않고 적어 둔 것

교차검수가 남긴 셋을 계약이 주장하지 않도록 문서에 박았다(`pi-extensions/decision-gate/README.md`
§ 교차검수가 남긴 한계 셋): `agent_settled` 핸들러도 await 되므로 consult 는 **정착 뒤를
막는다**(`-p` 종료·idle 복귀가 최대 8분 늦다; 실측 두 판은 1분 내) · argv 로 `reindex`·push·
외부 발신에 못 닿는 것은 회귀로 섰지만 **그 CLI 안이 읽기 전용이라는 것은 증명 안 했다** ·
다른 provider 의 같은 모델 이름은 일부러 다른 레일로 보는데 둘이 실은 같은 쿼터면 fail-closed
가 뚫린다.

### Chore

* `skills/openclaw` 를 그 런타임의 담당자에게 넘겼다 — `nixos-config` 로 이관(`362bcce` →
  `b18890a`). 이 리포에는 남기지 않는다.

## v2026.9.9 — 사람이 앞에 없는 동안 스스로 깨고, 끝나면 사람을 부른다

이 컷의 세 물건은 같은 문제의 세 면이다 — **사람이 보고 있지 않은 시간**. 시계가 세션을
깨우고(`heartbeat`), 게이트가 근거 없는 진행을 막고(`decision-gate`), 끝난 쪽이 사람을
부른다(`dm`). 나머지는 사람이 다시 앉았을 때의 면이다 — footer가 어느 모델인지 말하고,
`raw-paste`가 붙여넣기를 줄마다 제출하지 않는다.

그리고 이 컷은 **자르기 전에 문서를 먼저 검수했다.** `dm`은 오늘 두 커밋으로 들어왔는데
README·CHANGELOG·NEXT 어디에도 앉지 않았고, `home/AGENTS.md`는 c493395가 없애버린
게이트를 여전히 규칙으로 들고 있었다. 교차검수 한 판(`openai-codex/gpt-5.6-terra`,
2026-09-09)이 뒤의 것을 잡았다 — 목록 누락은 "안 적혔다"지만 그쪽은 **모든 하네스가 로드하는
파일이 없는 관문을 있다고 말하는 것**이었다.


### Added

* **`pi-extensions/heartbeat.ts` — 시계는 싼 쪽이고, 조건이 물건이다** (`/heartbeat 10m`).
  유휴 pi 세션을 타이머로 깨워 한 턴을 돌린다. 데몬 없음, 잡 저장 없음, 새 프로세스 없음.
  다른 하네스에도 시계는 있다(클로드코드·코파일럿의 "답변 안하면 진행"). GLG가 그걸 끄는
  이유는 시계가 아니라 빈칸이다 — *"왜 내 기억도 안쳐다보고 무슨 근거로 진행을 하냐는거야"*
  (2026-09-09). 그래서 값은 tick 지시문의 **순서**에 있다: 근거를 찾는다 → 세션 로그를 열지
  않는 사람도 닿는 자리에 남긴다 → 딱 한 걸음 → 근거가 없으면 어디를 봤는지 적고 멈춘다 →
  **그 다음에야** `HEARTBEAT_OK`. 침묵 토큰이 맨 끝인 것은 openclaw가 반대 순서를 실측했기
  때문이다: heartbeat 1330회, `NO_REPLY` 최장 529연속, 산출 턴당 6~8토큰 — 기본 프롬프트의
  정답이 판단보다 먼저 도착했고, 설계된 침묵과 반사적 침묵이 밖에서 똑같이 보였다.

  **prime-agent에서 코드는 0줄 가져왔다.** 그쪽 heartbeat는 구조상 데몬 전용이고
  (`in-process-agent-connection.ts:264` 이 `"Heartbeats require daemon mode"` 를 던진다),
  `scheduled-jobs.json` 은 못 읽으면 등록된 잡이 사라지는 종류의 상태다(족쇄 테스트 탈락).
  가져온 것은 문법(`[--every <iv>] [--steer|--follow-up] [지시]`, 10초 하한)과 정책 둘
  — 바쁘면 tick을 **버린다**(큐에 안 쌓는다), `steer`/`follow_up` 을 잡의 필드로 — 뿐이다.

  경계 둘을 코드와 사용자 면에 동시에 박았다. ① **사람이 `/heartbeat` 를 쳐야 시작하고 세션과
  함께 죽는다** — `session_start` 가 reason 전부(startup/reload/new/resume/fork)에서 disarm
  한다. `run.sh setup` 이 `pi-extensions/*.ts` 를 전부 링크하므로(run.sh:960) 이 핸들러가
  "이 기기의 모든 pi 세션이 이 파일을 싣는다"와 "아무도 안 부른 세션이 스스로 깨어난다"
  사이의 유일한 안전선이다. ② **`--steer` 가 이 집에서는 도는 턴을 못 끊는다** — 익스텐션이
  볼 수 있는 것은 `isIdle()` 하나이고 그 식은 `!_isAgentRunActive && !isCompacting`,
  즉 스트리밍과 컴팩션이 한 불리언 뒤에 있다. 컴팩션에 steer로 꽂는 것이 prime-agent가 명시한
  unsafe 케이스라 양 모드 모두 idle을 기다린다. 둘 다 주석이 아니라 `/heartbeat status`
  출력에 있다 — 이름이 약속을 어기면 그 부담을 사람이 진다(§Trust Agent Intuition).

  일부러 안 정한 것: 근거를 캐는 손이 tick 자신의 턴인지 형제인지, 그 기록이 어디 사는지
  ([#23](https://github.com/junghan0611/agent-config/issues/23),
  [#24](https://github.com/junghan0611/agent-config/issues/24)). tick 지시문이 둘 다 이름으로
  부르지 않으므로 나중에 정하는 것이 이 파일을 다시 쓰는 일이 되지 않는다. tick 상한도
  넣지 않았다 — 미정 사항을 코드로 굳히지 않는다. `ticks`/`dropped` 카운터로 보이는 것까지다.

  실측(2026-09-09, `openai-codex` 구독 레일, 유료 API 0원): 익스텐션만 싣고 66초 유휴 —
  tick 0, 지출 `$0.000`, `/heartbeat` 는 "Heartbeat is off." · `/heartbeat 15s <지시>` —
  4 tick 이 사람 손 없이 돌았고 상태줄이 `Heartbeat 15s · tick N` 로 살아 움직였다 ·
  `pause` — 35초 동안 tick 이 4에서 멈춘 채 설정 유지 · `clear` — 상태줄 사라짐.
  파서·10초 하한·미룸 판정·지시문 순서는 일회용 스크립트로 31건 확인(`/tmp/hb-check.ts`,
  영구 테스트 파일 아님). pi 0.85.1 실타입으로 `tsc --noEmit` 통과.

* **`skills/dm/` — 끝난 쪽이 사람을 부른다** (`ed52195`, `c493395`).
  긴 일은 사람의 턴이 끝난 한참 뒤에 끝난다. 알릴 길이 없으면 방향이 뒤집혀서, 사람이 주기적으로
  돌아와 확인해야 한다. 양식은 `DM <기기> <리포> <하네스/모델>` 다음 줄부터 본문이고 `--as`는
  필수다 — GLG가 기기·리포·하네스 셋을 동시에 돌리므로 본문만 도착하면 **누가 말하는지 몰라서
  답을 못 한다.** 그 셋이 좌표다.

  배관은 하루 안에 한 번 갈아끼웠다. 첫 컷(`ed52195`)은 OpenClaw cron announce였다 — 모델 턴 0은
  맞았지만 mini 방에 기계 알림이 사람 대화 사이에 쌓였고, 게이트웨이가 사는 기기에서만 돌았다.
  `c493395`가 **GLG가 지금 안 쓰는 유휴 봇의 Bot API 직송**으로 바꿔 둘 다 없앴다: 어느 봇의
  타임라인도 건드리지 않고, 어느 기기에서든 돈다. 토큰은 요청 URL에만 들어가고 stdout/stderr로
  새지 않는다. 실측(oracle 2026-09-09): 두 봇 경로 `messageId=204`/`463`, 이 컷 작업 중 실사용
  `messageId=206`.

* **`pi-extensions/raw-paste.ts` — 마커 없는 붙여넣기를 줄마다 제출하지 않는다.**
  Termux(폰) → ssh → tmux → pi 에서 여러 줄을 붙여넣으면 한 덩어리가 아니라 **줄마다 따로
  제출됐다.** pi 설정 누락도 tmux 설정 누락도 아니었다 — pi 0.85.1
  `packages/tui/src/stdin-buffer.ts`(444줄)는 bracketed paste 마커가 붙은 입력만 paste로
  인정하고, 마커가 오지 않는 경로에는 대비책이 **없다**(`grep -rn 'rawPaste|unmarked'
  packages/tui/src/` → 0 hit). 같은 pi 계열인 oh-my-pi는 같은 자리에 분류기를 갖고 있고
  (L81 `RAW_PASTE_CLASSIFICATION_TIMEOUT_MS`, L91 `isRawMultilineBurst`, L478–505 후보 버퍼링),
  그 커밋 `e6b3e1acf0`이 이 증상을 **"the original per-line submit bug"** 라 부르며 고쳤다(#5841).
  그래서 같은 폰에서 omp만 멀쩡했다. prime-agent 0.8.1(385줄)에도 없다 — pi보다 오래된 파서다.

  포크하지 않고 확장으로 막았다. pi 번들 안에 확장용 모듈 맵이 있고
  (`"@earendil-works/pi-tui": dist_exports`) 그 exports에 `StdinBuffer`가 들어 있다 — 확장이
  import 하는 클래스가 **러닝 TUI가 실제로 쓰는 그 클래스**라, 인스턴스가 이미 만들어진 뒤라도
  프로토타입을 감싸면 그대로 먹는다. 막은 구멍 둘: ① ESC 없고 완결 줄바꿈이 2개 이상인 stdin
  읽기를 paste로 승격, 한 붙여넣기가 여러 read로 쪼개지는 경우를 위해 첫 조각을 10ms 붙잡아
  합친다(평범한 Enter는 창 만료 시 원래 경로로 그대로 재생 — 10ms 지연뿐). ② tmux가 paste 안
  개행을 키 이벤트로 재인코딩하는 xterm 형식(`ESC[27;5;109~`) 복원 — pi는 csi-u 짝만 복원한다.
  **코드포인트는 제어바이트가 아니라 글자다: CR은 13이 아니라 Ctrl+M = 109로 온다.**

  검증은 스텁이 아니다. `pi-extensions/tests/raw-paste.test.ts` 8건을 **pi 실소스의 `StdinBuffer`
  클래스**에 대고 돌려 ALL PASS(`bun run`). 라이브 pi에서 `send-keys -l $'first\rsecond\rthird'`
  = 마커 없는 붙여넣기 그 자체 → 세 줄이 에디터에 **한 덩어리로 들어갔고 제출 0회, `$0.000`**
  (패치가 없으면 여기서 모델 턴 둘이 나간다). `/rawpaste`가 A(마커 미도달)와 B(재인코딩) 중
  어느 쪽이 발화했는지 카운터로 답한다. 상류가 이 구멍을 막으면 이 파일은 지운다 — PR은 내지 않는다.

* **`pi-extensions/decision-gate/` — 근거 없이 계속하지 않기 (#24)** (`2b2c19a`, `3059803`).
  담당자 턴이 `blocked`로 끝났을 때 계속 진행할 근거를 **기계로** 확인하는 조각. 여기 있는 것은
  lint 하나와 그 테스트뿐이다 — 엔진도 시계도 원장도 없다. G1(항목마다 인용, 없으면 불명-블로킹)과
  G3(§6이 §1의 날짜를 인용)을 검사하고 2026-09-08 실물 두 산출물을 픽스처로 같이 돌린다.
  교차검수(`openai-codex/gpt-5.6-terra`, 2026-09-08)가 lint를 통과하면서 "근거 없이 계속"이
  가능한 구멍 둘을 실제로 재현했고 둘 다 막았다. **G2(진행 경로에 push·금전·외부 발신 권한이
  없을 것)는 아직 GLG 결정 대기**라 익스텐션은 시작하지 않았다 — NEXT RAIL 8이 그래서 열려 있다.

* **omp task-agent 카탈로그를 이 집이 소유한다** (`3b089f7`, `52ba56f`).
  entwurf가 OMP를 다섯 번째 garden backend로 받아들인 것은 GLG에게 **보이는 잠수함 하나**를
  주기 위해서였다. 그런데 entwurf가 갖는 것은 주소·브리지·MCP·수신 확장이지 팀이 아니다. 아무도
  팀을 안 가져서 팀이 없었다 — 정찰 셋을 동시에 던지면 같은 모델의 사본 셋이었다.

### Changed

* **footer 두 자리.** ① 절대 컨텍스트 토큰(`8320dee`): `9.2%/1.0M`은 퍼센트가 먼저 오고 절대값이
  아예 없어서 거꾸로 읽힌다 → `235.6K/1M 23%`(쓴 값·창·퍼센트). `usage.tokens`가 이미 절대값을
  주므로 퍼센트에서 유도하는 것이 없고 해상도가 온전하다. ② model id를 1줄로(`6ccceb7`): i3wm
  타일이 좁아지면 `render()`가 오른쪽부터 자르는데 model id가 2줄 오른쪽에만 있어서 **어느 모델이
  답하고 있는지가 제일 먼저 사라졌다** — GLG가 실제로 일하는 레이아웃에서.

* **`pi/keybindings.json` — `alt+enter`를 줄바꿈으로.** `tui.input.newLine`에 추가하고, 그 자리
  기본값이던 `app.message.followUp`은 `ctrl+q`(pi의 Windows 기본값)로 비켰다. 폰 터미널이
  `shift+enter`를 못 보내기 때문이다. kitty 프로토콜이 꺼진 tmux에서 `alt+enter`는 `\x1b\r`로
  도착하고 pi가 그것을 `alt+enter`로 읽는다(`keys.ts:1289`) — tmux `extended-keys` 설정 없이 된다.

* **semantic-memory의 absent 게이트를 andenken에 돌려줬다** (`ad347ef` → `db33bd2`).
  읽기 호출이 데이터셋을 만들던 문제 — 쓰기 가능한 디렉토리에서는 빈 `openclaw.lance`를 조용히
  만들고 `count:0` + `exit 0`을 돌려줬다. 그건 밖에서 **"봇들이 아무 말도 안 했다"** 와 구별되지
  않는다. 래퍼에 게이트를 세웠다가, andenken이 네 축 전부에 대해 소스에서 고치자(`1e61698`)
  게이트를 넓히지 않고 **지웠다.** 계약 하나를 두 리포가 구현하면 어느 쪽이 참인지 아무도 모른다.

* **`home/AGENTS.md`의 dm 규칙이 배관을 따라잡았다.** `c493395` 이후에도 "Gateway host only
  (today: oracle) — elsewhere it exits 3"이 남아 있었다. 재측정: `dm.sh`에 host check는 **0건**
  (`--machine` 라벨 기본값뿐), 종료코드는 `2`/`0`/`5`뿐이다(`skills/dm/scripts/dm.sh:61,83,111`).
  없는 관문을 있다고 말하는 동안 오라클이 아닌 기기의 에이전트는 시도 자체를 하지 않았을 것이다.

### Fixed

* **`entwurf-peek`가 OMP 시민을 인정한다** (`13246f2`).
* **transcript 출력 경로를 `~/org/transcript`로 옮겼다** (`b54ecc3`).
* **`go-to-bed` 야간 가드를 껐다** (`4987c32`). `tool_call` 훅이 00:00–04:59에 `block:true`로
  **모든 도구**를 막고 bash 확인 문구를 한 번 실행해야만 풀렸다. 사람이 앉아 있는 세션용 물건인데
  시각만 보고 막아서, 새벽에 알아서 도는 작업이 시간 이야기만 하다 멈췄고 entwurf 테스트에서 새로
  깨어난 pi 형제들이 서로 자라고만 하고 도구를 못 썼다. `go-to-bed.ts.disabled`로 이름만 바꿔
  남긴다 — `run.sh`의 `pi-extensions/*.ts` 글롭에 안 걸린다.
* **Claude Code 설정 churn 정리.** fullscreen tui / Scroll 키바인딩을 넣었다가 되돌렸고
  (`3b84ae3` → `1418876`), artifact off · duration on 만 남겼다(`e1d8856`).

## v2026.9.4-wiring.1 — 선언과 실행이 갈린 자리를 하루에 다섯 번 만났다

이 컷에는 기능이 거의 없다. 전부 **문서가 말한 것과 코드가 하는 것이 갈려 있던 자리**이고,
다섯 건이 서로 다른 리포에서 같은 모양으로 나왔다 — 선언이 실행보다 작다고 말하거나,
크다고 말하거나. 갈림은 소리를 내지 않는다. 그래서 이 컷의 값은 고친 것보다 **다음에
소리가 나게 만든 것**에 있다.

### Changed

* **`forge` 스킬 실물을 `forge-config`로 넘기고 여기서는 연결만 한다** (`3b9f72e`). 이 repo의
  README가 자기 `forge` 항목을 스스로 반례로 지목하고 있었다 — *"thin pointer라 적혀 있는데
  361줄이 여기 산다"*. 이관의 근거는 취향이 아니라 로그였다: `bin/forge`를 만진 다섯 날짜가
  **전부** `SKILL.md`도 같이 만졌다. 한 변경에 두 리포 두 커밋. `forge-config` 담당자가 파일을
  byte-identical로 착지시키고(`dfe25c8`) 먼저 밀었고, 여기서 `git rm`+`ln`을 한 커밋에 담아
  이중 실물 구간을 닫았다. `sorge`·`voscli`·`incidentcli`에 이은 넷째다.

* **`LINKED_SKILL_NAMES` — 리포 이름과 스킬 이름이 처음으로 갈렸다** (`3b9f72e`).
  `LINKED_SKILL_REPOS`는 키를 리포명이자 스킬명으로 이중 사용했다. `sorge`는 둘이 같아 안
  드러났는데 `forge-config`가 `forge`를 소유하는 첫 사례라, 그대로 뒀으면 매 setup마다
  `skills/forge-config`를 찾다 못 찾고 *"link is dangling"* 거짓 경고를 냈다. 링크는 멀쩡한데
  경고만 뜨는 것이 제일 나쁜 종류의 거짓말이다.

* **`doctor:bins`가 조용한 실패를 이름으로 부른다** (`8ea458d`). provenance 대조는 이미
  있었다 — `env` 안에, ✅ 밑에. 배포가 건강한지 물을 때 사람이 치는 것은 `doctor:bins`이고,
  그것은 다섯 개 전부 초록을 냈다. 같은 순간 `env`는 `⚠ binary does not match the recorded
  build`를 내고 있었다. **검사가 없던 게 아니라 아무도 안 보는 자리에 있었다.** 이제 셋을
  가른다: `stale`(리포 소스가 배포본보다 최신 — 안 죽고 낡은 답을 준다) · `unprovenanced`(sha가
  `.provenance.json`과 다르다 — 안 죽고 우리가 가리킬 수 없는 코드다) · `arch`(다른 arch의
  기록). `wrong arch`는 원래대로 치명. 그리고 dictcli 독점이던 stale 검사를 Go CLI 넷에 돌렸다.

* **oracle이 첫 실행에서 두 건을 잡았다.** 그 기계는 aarch64에 원격이라 눈이 안 닿고,
  cross-compile을 안 하니 거기서만 참인 사실은 거기서만 검사된다. `denotecli(stale)`는
  예상했지만 **`bibcli(unprovenanced)`는 아무도 몰랐다** — 게이트 밖으로 얹힌 바이너리가
  거기 있었다.

* **`Pi ext / Pi skill: not linked` 오탐 제거** (`d34c720`). 요약이 `readlink`로 부모
  디렉터리 링크를 읽으려 했는데, semantic-memory는 확장에서 스킬로 옮겨갔고 `pi-skills/`는
  개별 링크 방식이 된 지 오래다. 읽을 링크가 없으니 "not linked"를 찍었다 — 확장 14개와
  스킬 46개가 링크돼 돌고 있는 기계에서. 세는 방식으로 바꿨다. **오라클 앞에 직접 서 봐서
  나왔지, 이 파일을 읽어서 나오지 않았다.**

### Added

* **`CLAUDE.md` 한 줄 — Claude Code가 이 집 `AGENTS.md`를 읽게 된다** (`ac35c02`).
  대조 실험(2026-09-04): 마커를 넣은 `AGENTS.md`만 둔 세션은 도구를 막으면 그 마커를 못 봤고,
  같은 마커를 `CLAUDE.md`에 넣으면 그대로 돌아왔다. 이 기계의 모든 세션 로그를 뒤지니 리포
  `AGENTS.md`가 주입된 사례는 **전부 그 리포에 이 한 줄이 있던 경우**였고, 45건 중 44건은
  전역 `home/AGENTS.md`였다 — 그게 배선이 있는 것처럼 보이게 만들었다. **오늘 하루 이 집에서
  일하면서 이 집 `AGENTS.md`를 한 번도 읽지 않았다.** 이미 16개 리포가 같은 줄을 갖고 있으니
  새 패턴이 아니라 누락이다. 같은 상태인 9월 활동 리포 13개는 횡단 발견으로 `sorge`에 넘겼다.

* **임베딩 유지보수의 자리를 `AGENTS.md`에 적었다** (`b835e2e`). `andenken-embed`는 andenken
  리포 안에만 있고, 나는 그것을 아침의 `forge`와 같은 누락으로 읽어 링크를 제안했다. 아니었다 —
  유료 임베딩과 파괴적 재구축을 라우팅하는 스킬이라 GLG가 **의도적으로** 전역에 두지 않았다:
  *"이 어려운 작업을 내가 아무나 불러서 하지 않거든."* 널리 보여야 하는 도구와 형태만 같고
  성질이 다르다. 그래서 스킬이 아니라 포인터를 둔다 — SSOT가 어디인지, 손이 둘뿐이라는 것
  (이 집 담당자 또는 andenken 담당자), 명령을 베끼기 전에 라우팅 표를 읽어야 한다는 것,
  전체 재구축 게이트는 에이전트가 못 넘는 대화형 `yes`라는 것.

### Docs

* **`emacs` 스킬이 감추고 있던 인자 형태** (`2510512`, `7554331`). `agent-denote-add-heading`은
  `(ID TITLE TAGS CONTENT AFTER-HEADING)`을 처음부터 받았는데 이 repo가 소유한 `SKILL.md`가
  그 형태를 안 적어놨고, 그래서 최소 네 집이 `:LLMLOG:` 헤딩을 raw elisp으로 손수 옮겼다.
  `description`이 "TAG 아니면 BODY"처럼 배타로 읽히던 자리도 고쳤다. 대소문자 감지 수선은
  doomemacs-config 커밋(`f752a07`)이 **설 때까지 미뤘다** — 미커밋 상태에서 적었으면 그 문장은
  두 시간 동안 거짓이었고, 거짓인 동안 아무 신호도 안 냈을 것이다.

* **`denotecli` — `date`는 생성 시각이지 수정 시각이 아니다** (`9825bbc`). `sorge`가
  `#+hugo_lastmod:`를 org 파일에서 직접 정규식으로 판 이유가 이 스킬의 JSON이 그것을 안 실어서고,
  그 과정에서 `HH:MM`을 잃어 같은 날 18:32 커밋을 21:55 도장보다 나중으로 셌다 — 없는 빚 1건.
  **문이 안 준 것은 사라지지 않고 남의 집에서 다시 태어난다.** 필드 표는 옮기지 않았다(옮기면
  그것도 혼자 늙는 사본이 된다) — 호출 자리에서 판단할 것만 싣고 전체 계약은 denotecli 리포와
  담당자 문서 id `20260222T090000`을 가리킨다.

* **README 스킬 수 정정** (`2510512`). `44 skills`라고 적혀 있었는데 실측 45였고 나열된 이름은
  43이었다(work 리포 링크 스킬 둘은 공개 목록에서 뺀다). 세 숫자가 서로 안 맞았다.


## v2026.9.4 — 대문이 읽는 법을 먼저 말하고, 태그가 릴리즈까지 간다

### Added

* **README 상단에 「How to Read This」.** 대문은 매뉴얼이 아니라 현관이다 — 프레임워크를 설치하려는 사람이 아니라 **한 운영자가 실제로 무엇을 돌리는지** 보러 온 사람을 위해 쓴다. 네 가지를 먼저 세운다: ① 이 repo는 엔진이 아니다(엔진은 entwurf) ② 조용할수록 건강하다, 스킬 수는 기능 목록이 아니다 ③ 온 이유별 3갈래 읽기 표 ④ **여기 문장은 영수증을 달고 다닌다** — 이 문서 자신에게도 적용된다. `AGENTS.md`의 「이 섹션을 읽는 올바른 방식」이 담당자용이라면, 이것은 방문자용 같은 자리다.

* **담당자 문서를 공개 면으로 연결했다.** README는 [§agent-config: 스킬 SSOT와 시험소 — 멀티하네스 이후](https://notes.junghanacs.com/botlog/20260312T174622)로, `AGENTS.md`는 denote id `20260312T174622`로. 대문은 **지금 무엇이 참인지**를, 그 노트는 **어떻게 여기까지 왔는지**를 말한다. 에이전트에게는 `--outline` 우선 읽기까지 붙였다 — 통째로 읽고 다시 쓰는 것이 그 문서를 망치는 방식이라서.

* **prime-agent가 벤치의 세 번째 주체로 들어왔다.** 앞의 둘과 성격이 다르다 — 남의 런타임을 재는 것이 아니라 **직접 기르는 팔**이다. 상류 Prime Agent의 RLM이 persistent Python REPL에 사는데, 이 포크는 그 언어를 갈아끼운다: GraalVM native image 위 Clojure/SCI workspace, H8(`edc3a3e8`)부터 **기본 커널이 clojure이고 fallback이 없다**(바이너리가 없으면 teaching error). 이유는 언어 취향이 아니라 legibility다 — "자연어는 탐색, Lisp는 공개 상태·계약·form". 성공 조건도 벤치 점수가 아니라 **GLG가 workspace form을 읽고 다음 설계를 판단할 수 있는가**다. 세 규칙(Python oracle 안 지움 / 커버리지는 말할 자격 / FAIL은 판정이 아니라 분류할 관측)과 entwurf#88의 coordination↔computation 경계를 함께 실었다.

### Changed

* **`compaction` 키를 파이 레퍼런스에서 뺐다 — 그리고 그게 정리가 아닌 이유를 남겼다.** README의 절 제목이 `Session Management — No Compact`였고, 하네스가 compaction에 못 박혀 있는 것처럼 읽혔다. 아니다: `~/.claude/settings.json`에는 compaction 키가 **아예 없고**, 라이브 `~/.pi/agent/settings.json`은 `enabled: true`다(둘 다 oracle 실측 2026-09-04). entwurf가 0.17.2 #94에서 `autoCompactEnabled`/`env.DISABLE_AUTOCOMPACT`를 `RETIRED_SETTINGS_SCALARS`로 넘기며 스위치를 돌려줬고 — 소유권 이전이지 상태 변경이 아니다 — 운영자는 어느 쪽으로도 선언하지 않기로 했다. `merge_settings`가 EXISTING-WINS라 이 repo의 `false`는 **돌아가는 기계에 닿은 적이 없다**. 새 기계에만 운영자가 버린 의도를 심고 있었을 뿐이고, 그게 이 repo가 다른 데서 drift bomb이라 부르는 모양이다. 이유는 키가 있던 자리에 `_no_compaction`으로 남겼다 — 기억으로 되살리지 못하도록. **설정이 강제해야만 도는 습관은 애초에 습관이 아니었다.**

* **OMP는 후보가 아니라 형제다.** entwurf `0.16.0`(2026-08-31)이 OMP를 **다섯 번째 garden backend**로 admit했고 이 호스트에 실제로 서 있다 — `omp/18.0.0`, `~/.omp/agent/extensions/`의 `entwurf-meta-omp`·`entwurf-receive-omp`, `mcp.json`의 native `entwurf-bridge`, `tools.xdev: false`(실측 2026-09-04). README와 `OMP.md`가 아직 "시민권 미착수"라고 말하고 있었다. `OMP.md`에는 문장을 지우지 않고 `[2026-09-04] 정정` 절로 C4·C5·C1만 닫았다. **닫힌 것과 열린 것을 표로 갈랐다**: 시민권(주소가 서는가, entwurf 소관)은 닫혔고, 위임 이득(GLG의 검수 홉이 줄어드는가, 여기 소관)의 D1–D5는 **전부 미측정**이다. 그래서 셋은 계속 안 한다 — `run.sh`에 `omp` 브랜치 없음, `nixos-config`에 없음, **`~/.omp`에 스킬 SSOT 주입 없음**. 이미 내 스킬셋으로 채워준 대상은 "스킬셋이 필요했는가"에 답할 수 없다.

* **entwurf 소비면을 0.17.2로 맞췄다.** 여섯 rail을 한 문단으로 세웠다 — Claude Code·Copilot·OMP는 mailbox self-fetch, Antigravity는 mailbox가 아예 없는 native-push, Codex는 delivery probe는 있으나 managed install lane은 아직, pi는 control socket 공급. 도구 목록에서 빠져 있던 `entwurf_resume_call`을 채웠다(이번 세션 MCP 스키마에서 읽음). Harness Support 표에 OMP 행을 넣되 "이 repo는 아무것도 배선하지 않는다"를 그 행의 내용으로 적었다.

* **GitHub 디스크립션을 교체했다.** 낡은 것이 셋이었다 — "Gemini Embedding 2"(은퇴, 지금은 Qwen3-Embedding-8B 4096d), "org-mode knowledge bases"(org 축은 프로덕션 비활성, 살아있는 것은 md 가든 축), "Pi extension"(방향은 pi 확장이 아니라 모든 하네스가 부르는 스킬). 스킬 수 42 → 43도 실측으로 맞췄다.

### Fixed

* **`tag-release`가 실제로 GitHub Release를 만든다.** 이전 스킬은 릴리즈를 문서 맨 끝 한 줄짜리 "Optional"로 뒀고, 그 결과가 그대로 나왔다 — `v2026.9.2`와 `v2026.8.10`은 태그만 있고 릴리즈가 없다(실측). **`git push origin "$TAG"`는 릴리즈를 만들지 않는다.** GLG가 github.com에서 읽는 것은 CHANGELOG가 아니라 릴리즈 노트 페이지이므로, 릴리즈 없는 태그는 취향이 아니라 **미완료 컷**이다. Make 단계가 pre-flight → tag/push → **`gh release create`** → stamp가 되고, 노트는 CHANGELOG 해당 절을 **그대로** 추출한다(두 번째 요약은 원문에서 흘러내린다). 빌드 산출물 첨부가 이제 선택 항목이다 — 사용자가 직접 만들 수 없는 바이너리에만, gitignore된 빌드 출력을 검토된 것처럼 붙이지 않는다. 릴리즈 없이 지나간 태그는 같은 세션에 backfill하고 그 사실을 말한다.

## v2026.9.2 — 코퍼스가 한 기계를 벗어나고, 게이트가 자기 결함을 적는다

### Added

* **세션 코퍼스 읽기면.** `session-recap`과 `improve-agent`가 `ANDENKEN_SESSION_CORPUS` 하나를 andenken 인덱서와 공유해, 디바이스별로 모인 코퍼스(`<corpus>/<device>/`)를 읽는다. 코퍼스는 라이브 경로 앞에 두 마디만 덧댄 모양이라 discovery·exact 선택·mangled-cwd 조회가 전부 루트 추가로 끝났다 — 스키마도 device 컬럼도 만들지 않았다. 측정: thinkpad 라이브 2,104 → 합집합 2,567 (+463 oracle) 0.07s. 헤더는 `[claude@oracle]`로 출처를 밝히되, **device는 수집처이지 생성처가 아니다**(두 기계가 `rsync -a`를 mtime 보존으로 주고받아 원본 방향은 판정 불가) — 그 경고가 docstring·`--help`·SKILL.md 세 곳에 라벨과 함께 다닌다.

* **`quota` 스킬 — 다섯 rail의 잔량을 한 번에.** Copilot 프리미엄, Z.AI GLM 5시간/주간, Codex 5h/weekly, Claude 5h/7d, Grok SuperGrok weekly. pace-aware TUI와 로컬 웹 뷰를 함께 열고, 두 번째 실행은 웹 서버를 토글한다. 다음 형제를 어느 rail로 보낼지 정할 때 쓴다.

* **`cloudflare` 스킬.** 개인 계정의 DNS·Single Redirect·Email Routing·터널을 브라우저 없이 조작하고 공개면을 검증한다.

* **푸터에 마지막 턴 시각과 캐시 효율.** `GLG HH:MM:SS · pi HH:MM:SS`(KST)로 마지막에 답한 쪽이 언제였는지 보이고, 비용 통계에 캐시 효율 배수가 붙는다. ACP 턴 회계를 쓰도록 고쳤다.

### Changed

* **추론을 OpenRouter로 흘리지 않는다.** OpenRouter는 임베딩/이미지 전용 개인 rail이고, 형제 호출은 승인된 구독·직접 엔드포인트만 쓴다. skill 전용 provider 키는 pi 모델 선택기에서 감춘다 — 고를 수 없는 것을 목록에 두지 않는다.

* **하네스 소유 경계를 실제 소유자에게 넘겼다.** Claude statusLine은 entwurf 소유임을 기록하고 미사용 사본과 심링크를 지웠다. entwurf가 소유하는 키를 settings fragment에서 뺐고, `antigravity/` 표면은 통째로 제거했다(설정·MCP 배선은 entwurf `install-agy-*`가 소유). Copilot은 `~/.copilot/skills`로 SSOT를 팬아웃하고, Kiro는 스킬면만 링크한다. 스크롤 제어는 하네스가 아니라 tmux가 갖는다.

* **형제 사이에서 사실이 건너가는 방식을 `AGENTS.md`에 규범으로 세웠다.** 남에게 건너가는 문장마다 근거 상태(측정/`file:line`/외부 아티팩트/미검증 인용)를 달고, 상속된 사실과 설계 제안을 다른 상자에 둔다. 근거 없는 주장은 오류가 아니라 단서이고, 회신은 "틀렸다"가 아니라 "영수증이 없어서 재봤다"이다. GitHub 이슈·코멘트에는 저자 표기를 붙여 에이전트 초안과 GLG의 목소리를 가른다.

* **`semantic-memory` 스킬을 호출자 계약 형태로 다시 썼다.** 5건으로 시작해 고르고 열기 — 정확한 제목/인물은 denotecli, 하루 전체는 timeline.

### Fixed / aligned

* **`git-hooks`의 경로 allowlist가 gitleaks에 닿지 않는다는 사실을 문서화했다.** `allowlist-paths.txt`와 `.git-hooks-allow`는 `parse_added_lines`만 먹이고, gitleaks는 필터되지 않은 diff를 받는다. 경로를 allow해도 gitleaks는 침묵하지 않고 스캔도 빨라지지 않는다 — 2.9GB 코퍼스가 47분 47초 스캔에 걸렸을 때 가장 그럴듯해 보였던 처방이 실제로는 아무것도 바꾸지 못했을 것이다.

* **접두 시크릿 룰 15개에 좌측 토큰 경계가 없다는 것을 미결로 기록했다.** urlsafe-base64 본문 한복판의 `r8_`/`hf_`가 매칭된다. **진짜를 놓치는 게 아니라 오탐을 더한다** — 그래서 긴급이 아니라 미결이다. 고치려는 사람이 밟을 함정도 같이 적었다: 룩비하인드는 gitleaks를 panic시키고(Go RE2), sed 일괄 치환은 이미 capture group을 가진 두 룰을 깨뜨리며, `useDefault`는 대부분의 서비스를 덮지 못하는 데다 기본 GitHub 룰 자체가 같은 결함을 갖는다. 순차 알파벳으로 만든 fixture는 global allowlist stopword에 먹혀 조용히 빠진다 — 안 터지는 fixture는 잘 도는 룰과 똑같이 보인다. 독립 세션 검수를 거쳤다.

* **`doctor`가 스킬 바이너리의 존재가 아니라 실행을 확인한다.** 파일이 있다는 것은 도는 것과 다르다.

* PRIVATE 봇 workspace 리포 둘(`workspace-bbot`, `workspace-glg`)을 identity 스캔에서 loose로 내렸다(시크릿 스캔은 유지). Z.AI 앱 리셋 시각이 베이징(UTC+8) 기준임을 명시하고, Grok rail은 SuperGrok weekly `creditUsagePercent`를 읽는다. youtube-transcript는 org md transcript 아래에 저장하고 데이터센터 yt-dlp에서 EJS solver를 켠다. README/ENV-SETUP/HERMES의 누적 문서 드리프트와 스킬 카탈로그 드리프트를 바로잡았다.

## v2026.8.10 — 세미 젠킨스의 복귀면: 폴라로이드에서 편집실로

### Added

* **`session-recap --session-file` exact selector.** Semantic session search가 돌려준 absolute `file`을 discovery 추측 없이 한 transcript의 spine으로 복원한다. Exact intent는 tmp·size·filename·skip 필터를 우회하고 discovery flags와 섞이면 fail-fast한다. Hit 주변의 `line`은 semantic-memory `--with-excerpt`, 전체 세션은 recap이 소유한다.

* **`entwurf-peek situation` record-backed board.** Garden id와 native session id를 meta-record로 exact join하고, record 사실·socket mirror·transcript 추정을 분리한 read-only projection을 세웠다. Entwurf #64 판정대로 caller-side research surface로 유지하되 dispatch·role·placement·liveness authority는 갖지 않는다.

### Changed

* **`/recall`을 한 세션 요약에서 복귀 편집실 입구로 재정렬.** Unfiltered situation, pi와 Claude 각각의 recap, NEXT·ROADMAP·git, session semantic과 garden semantic을 provenance를 보존한 채 함께 본다. `session-recap`은 폴라로이드, `situation`은 현재 형제들의 스토리보드다. 출력만 zero/mid-flight 상태에 비례하며 day-axis는 요청할 때만 연다.

* **멀티하네스 skip을 caller 기준 3상으로 명시.** pi는 pi만, Claude Code는 Claude만 자기 live transcript로 skip한다. Codex·Antigravity는 두 indexed corpus 중 어느 것도 쓰지 않으므로 양쪽 모두 `--skip 0`이다.

* **pi discovery를 현행 native UUIDv7 suffix 단일 규격으로 교정.** 폐기된 garden-id·UUIDv4·`entwurf-`·`delegate-`를 하위호환 OR로 되살리지 않는다. Filename은 흔적의 위치일 뿐이고 canonical `garden id ↔ nativeSessionId ↔ transcriptPath` 계보는 entwurf meta-record만 소유한다. Andenken의 paid corpus 회복은 별도 estimate/reindex gate 앞에 남아 있다.

* **형제 호출 운영 경계를 강화.** “repo 담당자를 새로 불러”는 dormant continuity resume이 아니라 fresh target-project steward다. 현재 surface가 cross-repo fresh cwd를 만들지 못하면 resume으로 대체하지 않고 product gap을 보고한다. Sibling provider는 승인된 direct/subscription rail만 쓰고 OpenRouter를 launch rail로 쓰지 않는다(entwurf #73).

### Fixed / aligned

* Native Claude Code permission mode를 `bypassPermissions`로 고정하고, entwurf가 소유하는 `defaultMode`와 agent-config fragment의 경계를 정리했다.
* Fable 모델 별칭을 `fable` / `claude-fable-5`로 canonicalize했고, 과거 제목 없던 CalVer CHANGELOG 두 절에 이름을 붙였다.

## v2026.8.7 — 걸어놓고 기다리던 턴이, 스스로 깨어난다

### Added (pi가 못 하던 것 하나)

* **`pi-extensions/background-bash.ts` — 느린 명령을 걸고 턴을 끝내면, 끝나는 순간 에이전트가 스스로 깨어난다.** pi의 내장 bash는 동기 전용이라 `pnpm check` 같은 것은 턴 전체를 막거나 tmux에 세워둘 수밖에 없었고, 세워둔 일은 사람이 다시 와서 봐야 했다. 실제로 관측된 실패 양상은 **"pnpm check 하겠습니다" 하고 턴이 끝나 키 입력을 기다리는 것**이었다. Claude Code에는 이 문제가 없다 — `run_in_background` + 완료 알림이 모델을 다시 부른다.

  pi 코어에 완료 후크는 없다. **그런데 필요가 없다.** `pi.sendMessage(..., {triggerTurn:true})`는 아무 비동기 콜백에서나 부를 수 있고, `agent-session.ts`가 턴 종료 후 큐에 들어온 메시지에 대해 continuation을 돌린다고 주석으로 명시하고 있다("queued by agent_end extension handlers"). 그래서 자식 프로세스의 `exit` 핸들러가 결과를 큐에 넣고 턴을 켠다. 턴이 이미 돌고 있으면 follow-up으로 붙는다. `goal.ts`가 `agent_end`에서 쓰는 것과 같은 기전이다. 도구는 `bash_background` / `bash_background_check` 둘, 커맨드는 `/bg`, 상태표시줄은 `⏳ n tasks`.

  **삽질로 배운 것 둘을 코드와 문서에 박아뒀다.** ① pi 자신의 `getShellConfig()`로 셸을 띄운다 — 그게 `bash -c`를 준다. `-lc`로 하드코딩했더니 로그인 프로파일이 실행되며 **OSC 이스케이프 바이트가 모델 컨텍스트에 주입**됐다. ② `detached:true` + `process.kill(-pgid, …)` — bash pid만 죽이면 `… | xargs sha256sum`이 계속 돈다. 5초 뒤 SIGKILL 승격은 **저장한 pgid**로 하며 리더 생사나 `task.child`에 걸지 않는다. 그 조건에 걸면 승격이 필요한 바로 그 경우(SIGTERM을 무시하고 리더보다 오래 사는 자식)에만 승격이 안 된다.

  타임아웃은 실패와 다른 상태(`timedOut`)다 — 호출자가 요청한 종료를 "고쳐서 다시 돌려라"로 보고하면 에이전트가 없는 버그를 쫓는다. 모델에 가는 tail은 OSC/CSI/DCS/CR을 걷어내되(디스크 원본은 그대로), CSI 종료 바이트는 `A-Za-z`가 아니라 **`@-~`**다 — 아니면 `ESC[200~`가 새고, 반대로 `ESC(0`의 다음 인쇄 문자를 삼킨다.

  잔여 위험은 감춘 게 아니라 적었다: 리더가 죽은 뒤 맨 pgid로는 소유권을 증명할 수 없어 5초 창 안에 재활용된 pgid는 맞을 수 있다. 없애려면 supervisor나 cgroup이 필요하다.

### Added (agent-stuff에서 들여온 것)

* **`review.ts` — pi에 없던 `/review`.** PR·기준 브랜치·커밋·미커밋 변경·폴더 스냅샷. Claude Code의 `/code-review`에 대응하는 자리가 pi에도 생겼다.

* **`goal.ts` — 목표 모드.** 목표가 active인 동안 `agent_end`마다 continuation을 주입한다. 토큰·시간 예산, error/abort 정지, 세션 tree 재구성까지 들어 있다. 수선 1건: continuation 큐잉 실패 경로가 `hasUI` 확인 없이 `ctx.ui.notify()`를 불러서, **headless entwurf 세션에서 터지며 진짜 원인을 삼켰다** — continuation 유실이 가장 안 보이는 자리다.

* **`continue.ts`** — `shift+alt+enter`로 멈춘 에이전트에 "continue" 한 번. `goal.ts`의 수동 짝.

* **`commands/discuss.md` — `/discuss` 계획 인터뷰어.** 라운드당 질문 3개 이하, 각 질문에 권장 답안과 이유. 구현 금지.

### Changed

* **`env-loader` 상태표시줄 압축 — `env: 4 vars loaded` → `🔑4`.** footer 상태줄은 모든 확장이 나눠 쓰고 **잘린다**. 시작 시 한 번 정해지고 다시는 안 바뀌는 사실에 18칸을 쓸 자리가 아니다. `glg-footer.ts`는 손대지 않았다 — 업스트림 `footer.ts` 미러라 우리 로직을 넣으면 다음 동기화마다 충돌한다. 확장이 `setStatus`만 부르면 저절로 얹힌다.

### Rejected

* **`trust-github-repos.ts` — 들여왔다가 뺐다.** origin owner가 `junghan0611`이면 프로젝트 신뢰 프롬프트에 자동으로 "yes, 기억"을 답하는 확장이다. pi 소스만 보고 "싸고 확실한 이득"이라 판단했는데, `~/.pi/agent/trust.json`을 열어보니 **`/home/junghan/repos/gh`가 이미 통째로 True**였다. 하위 리포는 상속받으므로 대신 답할 프롬프트가 애초에 없다. 남는 효과는 `~/repos/gh` 밖 클론의 자동 신뢰뿐이고, 그건 이득이 아니라 owner 이름을 곧 실행 승인으로 바꾸는 일이다.

## v2026.8.6 — 없는 것을 지시하던 문서와, 남의 것을 소유하던 설정

### Added (Upstage Solar provider)

* **`pi-extensions/upstage-provider.ts` — Upstage Solar를 OpenAI 호환 provider로 등록.** `api.upstage.ai/v1`을 pi의 `/model` 목록에 올린다. 이 파일의 핵심은 모델 목록이 아니라 **compat**이다: pi가 OpenAI 호환 엔드포인트에 자동 적용하는 기본값 중 Upstage가 거부하는 셋(`store`, `role: "developer"`, `tools[].function.strict`)을 막는다 — 문서만 읽고 붙이면 전부 깨지는 자리다. 등록은 `CATALOG ∩ GET /v1/models` 교집합이라 계정이 못 부르는 모델은 안 뜨고, 권한이 생기면 저절로 뜬다. `UPSTAGE_FORCE_MODELS`로 교집합을 우회할 수 있다(미승인 private beta를 "숨은 모델"에서 "보이는 에러"로 바꾸는 용도).

* **Solar Pro 4 등록 (512K) + Solar Open 2 두 값 교정.** Pro 4는 2026-08-06 GA. 컨텍스트 **524,288**은 Upstage 자신의 `SOLAR_CONTEXT` 표 값이고, pro3의 131,072를 찾았던 것과 같은 방식(과대 `max_tokens` → 에러 메시지)으로 API에 직접 물어 독립 확인했다. 같은 날 실측: 병렬·멀티스텝 tool calling, 160K 토큰 프롬프트에서 바늘 2개 회수, 근거 없을 때 조항을 지어내지 않는 거절.

  **reasoning 척도가 Pro 3의 역이다** — 필드를 생략하면 추론이 **켜져** 있고 `low`는 끄는 값이 아니라 켜는 값이다. `PRO3_THINKING`을 재사용했다면 pi의 `/thinking off`가 `"low"`를 보내 **추론이 없다고 믿는 세션에 추론 토큰을 계속 청구**했을 것이다 — 에러가 안 나서 안 보이는 종류다. `FULL_EFFORT_THINKING`이 그 척도를 담는다.

  같은 매핑이 `solar-open2`에도 이미 틀려 있었고, Upstage 문서가 이제 그 모델에 전용 행을 준다. open2의 컨텍스트도 출시 블로그의 1M에서 **262,144**로 고쳤다 — Upstage 설치 스크립트가 그 값을 쓰고 모델을 256K로 표기한다. 1M은 웨이트 스펙이지 엔드포인트가 받는 값이 아니다. 둘 다 파일 안에 "미검증 추측, 재확인 요망"으로 표시돼 있던 값이다.

  가격은 프로모(무료 → 90% 할인)가 아니라 **2026-09-11부터의 정가**를 박았다. 카탈로그에 시간 가변 가격이 없고, 이 repo는 이미 낮게 읽힌 비용 추정의 대가를 치른 적이 있다.

### Added (skills & commands)

* **`timeline` — GLG의 시간축 관측소.** 어느 세션·리포에서든 하루를 깊이 0/1/2/3(시간블록·저널헤딩·에이전트스탬프·커밋/노트)으로 한 KST 축 위에 세운다. `collect.py`가 LOCAL FULL(`events.jsonl`, 로컬·gitignore)을 만들고 `query.py`가 꺼낸다. 스크립트는 HOME 앵커라 CWD와 무관하게 돈다. 계약(고정 KST, 반개방 `[from,to)`, 자정은 시작일 귀속, 0건은 ok가 아님, sqlite 직접 열기 금지)을 스킬 문서가 들고 있어 재도출하다 틀리는 일을 막는다. 이후 projection이 **자신을 읽은 기계 이름을 적도록** 고쳤고, `garden2wikidocs`를 garden/product로 등록했다.

* **`/authologplay` 커맨드** — 어쏠로그 유희 한 판(원석 → 가든 코어 글·연결·GLGMAN Universe 이미지).

* **`glg-image` now carries its own Gemini image generator.** A zero-dependency Node CLI mirrors the pi `generate_image` REST path, loads `GEMINI_API_KEY` itself, accepts exact prompt files and explicit project output paths, and works from Claude Code/Codex/Antigravity without a native image tool. General document-image generation is the default; the GLGMAN world block is applied only when that universe is requested.

### Changed (search surface)

* **`exa-search`가 기본 웹 검색면, `brave-search`는 폴백.** Exa는 키워드·의도 검색을 모두 하고 직접 `fetch`가 막히는 페이지를 크롤러가 읽어준다(검색당 약 $0.007). Brave는 Exa가 싸게 주지 못하는 것으로만 자격을 얻는다 — 월 2000건 무료 한도의 대량 조회, 국가 스코프, freshness 창.

### Fixed

* **`brave-search` 병렬 호출 429 — 요금제 한도지 소진이 아니다.** 무료 플랜이 **1 req/sec**이라 병렬 호출이 실패했다. 호출을 직렬로 늦추고, 매 실행이 남은 월 쿼터를 stderr에 찍게 해서 "키가 죽었다"는 오진을 막는다.

* **agenda 도장을 성공한 push 뒤로 한정.** 로컬 커밋에 도장을 찍으면 어젠다의 커밋 링크가 해석되지 않는다. 도장은 원격에 올라간 뒤에만 찍힌다.

* **`tmux` 스킬 — 에이전트가 만든 세션이 사용자에게 보이게.** private socket(`-L`/`-S`)에 만든 세션은 살아 있어도 사용자의 `tmux ls`에 **안 보인다**. 기본 소켓만 쓰도록 못 박고, `-f /dev/null`(사용자 tmux.conf를 버려 스크롤백이 잘림), 출력 리다이렉트(pane이 빈 화면이 됨) 함정도 문서화했다.

* **`run.sh` — 죽은 pi 확장 심링크와 `ensure_link` 백업 청소.**

* **git-hooks: `junghan0611/apply`를 loose로 강제.** 이력서는 실제 고용주 이름을 적어야 한다. origin URL로 판정하며 시크릿 스캔은 그대로 켜둔다.

### Docs

* **`bibcli` — URL 원샷 입수 핸드북.** 유튜브·책·블로그·웹 URL을 주면 `save` → 스타일·키 판단 → `pin --sync`로 **같은 세션에** Zotero 적소 분류와 인용 키를 확정한다(시점 분리 금지). 책 경계를 zotero-config 의례와 맞추고, 외부 캡처 동기화 반사와 SSOT 교리를 적었으며, 검색 필드를 정정하고 `sync`를 read-only로 표시했다.

* **역할 기반 조율(role-based coordination) 정의.** 조율은 모델·백엔드·지위가 아니라 **역할**이다. GLG가 어떤 형제를 조율자로 지명하면 그가 그 일의 라우팅 지점이 된다 — 저장소가 어디든, 각 세션을 누가 열었든. 교차 리뷰는 판결이 아니라 협업이며, 발견된 공백은 루프가 작동한 증거다.

* **들여쓰기 기본을 탭으로.** 프로젝트 스타일/린터가 달리 요구하지 않는 한.

* **`memory-sync` / `semantic-memory` — flock 잠금 반영, 자기 매칭 `pgrep` 안내 수정, 영어 본문화.**

* **`emacs` — 멈춘 데몬 복구 절차와 `add-history`/`add-link` 계약 명시.**

* **`gogcli` — blogger 면과 최소 스코프 인증 규칙.**

### Removed (surfaces with no consumer left)

* **Telegram bridge surface retired — `pi-entwurf`의 소비자 소멸.** 이 트랜스포트를 쓰던 Oracle 상주 세션(`pi-entwurf`, tmux, `@glg_entwurf_bot`)이 은퇴했고, 그 계보의 저장소 `junghan0611/pi-telegram`은 2026-04-24에 아카이브됐다. 그래서 `setup_links`의 `telegram.json` 생성 블록과 `setup_npm`의 `pi install git:github.com/badlogic/pi-telegram`을 걷어냈고, setup은 이제 남아 있던 `~/.pi/agent/telegram.json`을 **지운다**. README의 Persistent Agent 절·Harness 표 행·생태계 표 행과 `pihome` 별칭도 함께 내렸다.

  **지운 실효는 하나였다:** 남겨두면 확장이 매 세션 토큰을 읽고 폴링은 걸지 않아 **모든 pi 세션 상태바에 `telegram disconnected`를 영구 표시**했다. 에러가 아니라 "토큰은 있는데 아무도 안 쓴다"는 표시였다.

  **되살릴 때 필요한 좌표** — 역할이 언제 어떤 형태로 돌아올지 모르므로 남긴다. 업스트림 [`badlogic/pi-telegram`](https://github.com/badlogic/pi-telegram)(마리오 체크너, pi 저자)은 **아카이브가 아니다**. 다만 2026-04-04 이후 커밋이 없다(우리 설치본도 같은 `cb34008`). 봇 `@glg_entwurf_bot`은 **토큰이 여전히 유효**하고 `~/.env.local`의 `PI_ENTWURF_BOT_TOKEN`도 손대지 않았다 — 봇을 텔레그램에서 지울지는 이 스크립트의 판단이 아니다. 복구는 `pi install git:github.com/badlogic/pi-telegram` + `telegram.json`(`botToken`/`botId`/`allowedUserId`) 재생성이면 된다.

  **이름 함정(반드시 기억할 것):** `junghan0611/pi-telegram`(아카이브)과 `badlogic/pi-telegram`(업스트림)은 **이름만 같고 다른 물건**이다. 전자는 설명이 *"Hierarchical agent orchestration system with JSON-RPC 2.0"* — 텔레그램 브리지가 아니라 **entwurf의 조상**이다. "pi-telegram 정리"라고만 읽으면 살아 있는 쪽을 지운다.

  패키지 언인스톨은 **자동화하지 않았다**. `pi uninstall git:github.com/badlogic/pi-telegram`은 운영자 몫이다 — 이번 실행에서 설치하지도 않은 패키지를 걷어내는 setup 스크립트는 사람을 놀라게 한다.

* **Gemini CLI (legacy) 면 제거 — 바이너리가 사라졌다.** `gemini`는 이 머신 PATH에 없다(`agy`는 살아 있다). 저장소의 `gemini/` 디렉토리와 `setup_links`의 두 섹션(`~/.gemini/settings.json`, `~/.gemini/skills`)을 걷어냈고, setup은 남아 있던 그 두 **심링크만** 지운다. 스킬 팬아웃은 6면 → **5면**.

  ⚠️ **`~/.gemini/`를 통째로 지우면 안 된다.** 이름과 달리 그 디렉토리는 Gemini CLI의 집이 아니라 **Antigravity의 집**이다 — `antigravity-cli/`(settings·skills)와 `config/`(live-runtime MCP 경로)가 거기 산다. 정리는 legacy 심링크 둘로 한정했고, 그 이유를 `run.sh` 주석과 README에 박아뒀다. 실행 후 Antigravity 3경로 생존을 확인했다.

  함께 정정: README가 `antigravity/mcp_config*.json`을 링크한다고 적고 있었는데 **그 파일은 존재하지 않고**, agy MCP config는 entwurf의 `install-agy-bridge` adapter 소유다(심링크를 걸면 adapter가 REFUSE한다). `run.sh` 주석은 이미 맞게 적혀 있었고 README만 뒤처져 있었다.

* **`autoresearch.*` 실험 발판 제거.** 2026-05-07 `session-recap` 지연 최적화 세션이 남긴 저장소 루트의 추적 파일 4개(`autoresearch.sh`, `.checks.sh`, `.jsonl`, `.md`). 실험은 **결론이 났고 반영됐다** — `3af11d9`(bounded deque로 마지막 N 메시지만 유지). 성과는 코드에 남았고 발판만 루트에 남아 있었다. `autoresearch.md`가 참조하던 `autoresearch.ideas.md`는 애초에 존재하지 않았다.

### Changed (pi 설정 — 파일 둘을 레퍼런스 하나로)

* **`pi/settings.server.json`을 `pi/settings.json`에 접었다.** 새 구조는 `_common` + `_workstation`/`_server` 오버레이이고, `_` 접두 키가 산문을 나른다(JSON엔 주석이 없다). `setup_links`가 `is_server_device()`로 오버레이를 골라 `jq '(._common) * (.[$ov])'`로 평평한 fragment를 만든 뒤 `merge_settings`에 넘긴다. **이 repo는 설정을 참고하는 곳이지 라이브 저장소가 아니다** — 그 문장을 파일 맨 위 `_reference`에 박았다.

  두 파일을 유지할 이유가 없었다: entwurf `packages[]` 항목과 `lastChangelogVersion`(둘 다 우리 것이 아님)을 빼고 나니 **진짜 차이가 `defaultThinkingLevel` 하나**였다. 스칼라 하나 때문에 파일 전체를 복제해두면 그 복제본은 반드시 어긋난다.

* **`packages[]`에서 entwurf 제거 — 소유자가 둘이었다.** entwurf는 자기 `./run.sh install`로 `~/.pi/agent/settings.json`의 `packages[]`에 스스로를 user-scope citizen으로 등록하고 `remove-user-scope`가 그 역이다. 우리도 선언하고 있었으니 소유자가 둘이었고, entwurf는 절대경로를 쓰는데 우리 fragment는 상대경로여서 EXISTING-WINS 병합이 **영원히 화해시킬 수 없었다.** `run.sh`의 주석은 이미 "설치면은 entwurf에 맡긴다"고 적고 있었는데 **데이터만 그 말을 안 따르고 있었다.**

* **`packages[]`를 통째로 없앴다 — 이 파일은 이제 pi 패키지를 하나도 선언하지 않는다.** entwurf만 빼는 것으로는 부족했다: `merge_settings`가 배열을 **단일 leaf로 비교**하는데(jq 병합이 배열을 통째로 대체하므로) live의 `packages`는 entwurf가 자기를 추가해 자라므로, 우리가 그 키를 선언하는 한 두 배열은 **항상** 달라 경고가 계속 떴다. 키를 없애니 비교할 것이 없어 **경고가 사라졌다**(실행 확인).

  andenken도 함께 뺐다. 에이전트는 **`semantic-memory` 스킬**로 닿고 그건 모든 하네스가 부를 수 있으니, 설정 항목이 필요 없다. **알아둘 결과:** andenken이 pi 패키지로 등록된 적 없는 기기에서는 pi의 `session_search`/`knowledge_search` registerTool이 **없고** 스킬이 유일한 문이다. 이미 등록된 기기(이 워크스테이션 포함)는 그대로 동작한다 — EXISTING-WINS라 live에서 지워지지 않는다. 이게 의도한 모양이다: 모든 하네스가 공유하는 한 면이지, pi 전용 편의가 기준면이 아니다.

* **`entwurfProvider.mcpServers`도 뺐다 — 같은 이중 소유였다.** entwurf의 `./run.sh install`이 그 면을 실제로 쓴다(`scripts/smoke-acp-mcp-live.ts`가 명시). live에는 bare stable bin `entwurf-bridge`가 기록되고 그건 entwurf가 소유한 `~/.local/bin` 심링크로 해석된다(실물 확인). 우리는 절대 `start.sh` 경로를 박아두고 있었으니 두 번째 소유자였고, 값이 다른 형태라 화해가 불가능했으며, **entwurf가 자유롭게 옮길 수 있는 경로를 우리가 고정**하고 있었다. `entwurfProvider`에 남긴 `skillPlugins`는 이 repo가 만드는 소비자 플러그인 팜을 가리키므로 진짜 우리 것이다.

  결과: 남은 divergence 경고는 `defaultProvider`/`defaultModel`/`defaultThinkingLevel`/`compaction`뿐이고, 이것들은 **GLG의 실제 live 선택**이다. 소유권 충돌이 아니라 레퍼런스가 제 역할을 하는 것 — "이 기기는 참고값과 이만큼 다르다".

* **`scripts/` 제거.** 안 쓰는 `pi-entwurf.sh` 하나뿐이었다(은퇴한 상주 세션의 런처). 저장소·홈 어디에도 참조가 없음을 확인했다.

### Docs (drift sweep — 문서가 없는 것을 지시하고 있었다)

* **폐기된 entwurf 도구를 실사용으로 지시하던 자리 정정.** `AGENTS.md`가 "`entwurf_send`로 지시를 보낸다"고 적고 있었는데 그 도구는 entwurf #50 하드컷으로 사라졌다 — 읽고 그대로 호출하면 실패한다. Codex/Antigravity 검증 문장의 `entwurf_resume`, README의 `entwurf`/`_resume`/`_send`/`_peers` 행도 v2 표면(`entwurf_v2`/`peers`/`self`/`inbox_read`/`fresh_call`/`register_native`, 0.13.1)으로 교체했다.

* **`AGENTS.md § Release — entwurf Install Mode` 삭제.** `run.sh`의 `ENTWURF_INSTALL_SPEC`/`ENTWURF_TRACKING_REF`, `git:` 패키지 항목, `setup_npm()`의 `git checkout -B main origin/main`, v0.5.0 prerelease 창 — **어느 것도 존재하지 않는다**(entwurf는 0.13.1). 고치지 않고 지웠다: 이 repo가 소유하지 않는 설치 모드에는 이 repo가 문서화할 설정이 없다. 대신 `§ Version Pinning — who pins what`으로 대체해 **entwurf는 스스로 핀하고, 우리가 핀하는 것은 평가 대상 런타임(`HERMES_TAG`)** 이라는 비대칭을 적었다.

* **생태계 표에서 entwurf의 Telegram 행 삭제.** entwurf `src/`에도 README에도 telegram 코드가 한 줄도 없는데 전송 계층으로 등재돼 있었다.

* **수치 정합:** 스킬 41→42, commands 표 6→8(`/authologplay`, `/scaleplay` 누락), `pi/` 표 3→4(`settings.server.json` 누락).

### Added (bench)

* **`./run.sh setup:hermes` — 평가 대상 런타임을 이 repo가 직접 세운다.** `HERMES_TAG`로 버전을 고정하고 `.#minimal + anthropic`으로 작게 설치한다. `setup`에 포함하지 않는다(콜드 빌드 ~1000 파생). 자세한 근거는 README `§ Agent Runtime Bench`.

### Skills

* **`entwurf-peek` 문서 정정 (코드 수선은 랜딩 후).** description이 "`entwurf_peers`는 control socket 있는 세션만 보여주므로 내가 메운다"고 **존재 이유부터 거짓**을 말하고 있었다 — peers는 이제 meta-record citizen을 전부 보고한다. 자리를 다시 그었다: **peers = citizen 존재/liveness, peek = transcript heuristic 상태**. sync/`Mattering...` 프레이밍은 은퇴(v2는 fire-and-forget 전달만). placement 비권위를 두 곳에 박았다. `trace`의 `Session ID:` 매칭이 죽어 있다는 경고와 대체 방향(fresh-call nonce → callback sender envelope)을 달았고, 파서 교체는 entwurf `mux-placement` 랜딩 후 acceptance fixture로 한다(entwurf PM 합의, `NEXT.md [2026-08-06]`).

* **`glg-image` now carries its own Gemini image generator.** A zero-dependency Node CLI mirrors the pi `generate_image` REST path, loads `GEMINI_API_KEY` itself, accepts exact prompt files and explicit project output paths, and works from Claude Code/Codex/Antigravity without a native image tool. General document-image generation is the default; the GLGMAN world block is applied only when that universe is requested.

## v2026.7.14 — 스킬면 SSOT + 검증 게이트: 도구가 조용히 거짓말하지 못하게

### Decided (스킬면 소유)

* **바이너리 스킬의 스킬면은 agent-config가 단독 소유한다 — SKILL.md도, 배포 바이너리도.** 형제 repo는 **코드만** 갖는다. lifetract가 자기 `run.sh deploy`로 스킬 자리에 직접 쓰고 자기 SKILL.md까지 품고 있었는데, 둘 다 뺐다(gitcli는 `6613a23`로 이미 그 형태였다). 소유가 둘이면 어느 쪽이 참인지 아무도 모른다. 옛 lifetract deploy는 "세 자리 SHA256 일치"를 검사했는데 `~/.claude/skills`가 `agent-config/skills`로 걸린 심링크라 **한 자리를 두 번 세고 세 자리를 봤다고 말하고 있었다** — 하필 "검사가 검사인 척하는 것"을 죽이려고 만든 물건이.

### Added (게이트 + provenance)

* **스킬 바이너리 설치를 형제 repo의 테스트 스위트 뒤에 세웠다.** `run.sh setup:build`의 `go_build`가 이제 (1) 소스 repo의 테스트를 통과해야 하고 (2) **미커밋 소스를 거부**한다. 통과한 빌드만 스킬 자리에 앉는다.

* **`skills/.provenance.json` — 무엇이 깔렸는지 스킬면이 적는다.** 툴별로 `vcs_revision`(커밋), `src_tree`(소스 트리 해시), `sha256`(설치된 바이너리)을 기록한다. 이름을 댈 수 없는 스냅샷은 재현 가능한 게 아니라 그렇게 보일 뿐이다. 타임라인 축(`~/repos/gh/junghan0611`)이 이 스킬들의 숫자를 events.jsonl에 역사로 적는데, 자기 collector 해시만으로는 **어느 lifetract가 그 행을 냈는지** 말할 수 없었다. `./run.sh env`가 툴별 revision을 찍고 기록된 빌드와 다르면 경고한다.

### Skills (시간 계약)

* **gitcli v0.4.0 — KST 시간 계약 채택.** author timestamp, offset-aware 파싱, `\x1f` 구분자, `--all --no-merges`, sha dedupe, 심링크 repo 추적. timeline과 29일 표집에서 **full sha 집합이 완전히 일치**한다. 가장 큰 발견: `~/repos/gh/org`가 심링크라 **gitcli가 태초부터 못 보고 있었다**(257커밋, 올해만 201개) — Org 지식베이스 전체가 시간축에서 빠져 있었다. SKILL.md에서 더는 돌지 않는 예제 4개(`pi-mono`)도 함께 정리했다.

* **lifetract — 빈 답은 `null`이 아니라 `[]`다.** 7개 커맨드가 빈 창에서 `null`을 내던 것을 `[]`로 고쳤다(에이전트가 `len 0`을 순회하지 못하고 터지던 자리). `status`는 `warnings` 키를 상시로 내고, DB 부재는 조용한 빈 답이 아니라 **에러 + exit 1**이다.

* **lifetract — `steps_daily` 시간축 hardfix (9년치 복원).** Samsung export의 `day_time`은 epoch ms가 아니라 `"2026-07-13 00:00:00.000"` 문자열인데 코드 두 곳이 `strconv.ParseInt`로 읽고 있었다. 조회 경로는 파싱 실패를 `continue`로 삼켜 **CSV 폴백이 모든 창에서 항상 `[]`** 를 냈고, import 경로는 `create_time`으로 폴백해 **DB에 틀린 날짜를 심었다** — 2017-03-04~2025-07-14의 3,019행이 export 덤프 시각인 2025-07-15 하루에 압사했고(24,157,387보), 최근 1년치는 하루씩 밀린 채 나가고 있었다. 행수가 맞아서 손실 가드는 조용했다(`hrv`가 빈 껍데기 1,058행을 세던 것과 한 테이블 건너 같은 병). 고친 것: `day_time` 두 형식 공용 판독, `create_time` 날짜 폴백 **삭제**(못 읽으면 `invalid++`), 최신 `update_time` 기준 dedupe, 미래·동률 충돌 거부, **`steps_daily.date` UNIQUE 강제**(스키마 주석에만 있고 코드엔 없던 불변식), DB 조회의 `SUM` 제거. `--days N`은 단독·경계 조합 모두 **오늘 포함 정확히 N일**로 통일했다(전엔 단독 형태만 N+1일이라 "7일 평균"이 8일을 7로 나눴다). 손실 가드는 rejected 증가가 실제 감소를 가리지 못하도록 정상 baseline의 accepted-row shrink를 그대로 막는다. 133 tests·vet·race·TZ 3종, 실 DB 202,479행, CSV↔DB 3,381일 전수 일치. `hrv`는 은퇴했다 — export에 `rmssd` 컬럼이 아예 없어 1,058행이 전부 `0.0`으로 앉아 있던 빈 스트림이다.

### Changed (설치면 소유 경계 — entwurf issue #46)

* **entwurf consumer install을 놓았다 — entwurf가 자기 setup을 소유한다.** `run.sh setup`에서 entwurf 소비자 설치를 제거하고, antigravity의 agy MCP 설정을 entwurf adapter로 넘겼다. 잔여 배선(pi settings fragment 2개, antigravity `statusLine`, setup의 whole-file symlink)은 [issue #46](https://github.com/junghan0611/entwurf/issues/46)에서 계속 닫는다.

### Norms (검수 보고)

* **검수 보고는 자기평가가 아니라 상태 변화로 연다.** 실제 사건이면 영향과 복구를 앞에 두고 소유는 그 아래 한 줄 사실로 적는다. 크로스리뷰는 누가 옳았나가 아니라 **함께 무엇을 찾아 기웠나**로 기술한다. 발견된 구멍은 루프가 작동한 증거다 — 정정 아래 자기를 랭킹하면 그날의 일이 묻히고 긴 레인에 필요한 주도권이 깎인다. (`home/AGENTS.md § Entwurf and Peer Work`)

* **`improve-agent` — Claude Code 세션을 읽고, `--says`와 단일 시계를 얻었다.** 불평이 "에이전트가 *어떻게 들렸나*"일 때 단어 수가 아니라 오프닝 프레임을 보도록 했다. 회귀 테스트 8개.

* **`commit` 스킬 — 명시 요청된 push를 허용한다.** 커밋 요청만으로는 결코 push를 유추하지 않는다. GLG가 그 세션에서 명시할 때만 에이전트가 실행하고, 성공 후 어젠다에 도장을 찍는다.

### Removed (닿지 않는 면을 지운다)

* **OpenCode를 걷어냈다 — 배선이 없는 하네스를 지원한다고 적어두지 않는다.** README는 스킬이 `~/.config/opencode/skills/`로 팬아웃한다고 했고, `AGENTS.md`는 semantic-memory가 거기 뜬다고 표에 경로까지 적어뒀고, 담당자 스킬은 그 자리를 "디렉토리 통링크"로 그려뒀다. **`run.sh`에는 OpenCode 분기가 없다 — 문자열조차 없고, 그 링크를 만든 적이 없다.** 문서 셋이 서로를 뒷받침하며 존재한 적 없는 배선을 증언하고 있었다. 닿지 않는 하네스를 지원 목록에 얹어두면 그 목록 전체가 확인되지 않은 말이 된다. 실제 팬아웃은 여섯 곳(claude / pi / claude-plugin / codex / gemini / antigravity)뿐이다. OpenClaw(봇 4대)는 실재하므로 그대로 둔다.

* **은퇴한 Gemini 임베딩 스위트를 걷어냈다** (andenken `60b3606`). 라이브에서 Gemini로 임베딩하는 것은 아무것도 없다 — `model-presets.ts`에 gemini 프리셋이 없고, 세션 축과 가든 md 축 모두 OpenRouter Qwen3-Embedding-8B 4096d로 돈다. 스위트는 768d를 못박고 있었는데("outputDimensionality: fixed 768d") Gemini가 그 기본값을 3072로 바꾸면서 assertion 셋이 빨개졌고 그대로 빨간 채였다. 라이브 소비자가 눈치 못 챈 게 아니라 **라이브 소비자가 없었다**. `./run.sh test`가 이제 143 통과 / 0 실패다. **늘 실패하는 검사는 사람에게 모든 검사를 무시하도록 가르친다** — 진짜 실패가 그 옆을 걸어 지나가는 길이 그렇게 난다. 오늘 lifetract에서 죽인 병("검사하지 않은 것이 합격으로 보인다")의 거울상이다.

### Docs

* **README를 현재 정보로 끌어올렸다.** 다섯 자리가 사실과 어긋나 있었다: 스킬 목록이 31개(실제 41개), 스킬면 단독 소유와 빌드 게이트·provenance가 아예 없음, 임베딩 축(Qwen 4096d) 미기재, `pi-extensions` 표에 없는 `control.ts`가 있고 있는 `glg-footer.ts`가 빠짐, "Entwurf target policy: pinned/installed here"(이제 거짓 — consumer install을 놓았다). 확장면이 **왜 줄어드는지**도 처음 적었다: 확장은 pi 안에서만 살고 스킬은 어디서나 산다.

* **가든 소유를 `junghan0611/garden`으로 정정.** `junghanacs` org는 은퇴했다 — 링크하지 않는다.

* `autholog` 방 seed 정책 갱신, 기본 모델·가용성 라벨 갱신.

## v2026.7.2 — gogcli upstream 전환

### Changed

* **gogcli: 포크 로컬빌드 → nixos-managed 글로벌 upstream `gog`.** `junghan0611/gogcli` 포크 번들을 은퇴하고 upstream `steipete/gogcli`(v0.31.1)의 글로벌 설치(`~/.local/bin/gog`, nixos-config `scripts/external-packages.sh install gog`)로 전환했다. `run.sh`에서 포크 clone/build·스킬디렉토리→PATH 심링크·번들경로 검증 4곳을 제거하고 `command -v gog` PATH 검증으로 바꿨으며(실파일은 건드리지 않고 stale 심링크만 청소), `home/AGENTS.md`에 "Tooling and Skill Binaries — SSOT" 섹션(pnpm 단일소스, 글로벌 upstream 도구, sibling-repo CLI 번들 예외)을 추가했다. 배경: 과거 amd64 번들은 aarch64(oracle 봇)에서 실행 불가였고, upstream이 포크보다 최신 = 포크 불필요 확정.

### Config

* **`openclaw-config` git hook mode is forced to loose.** The repo is private memory/config data, so identity-term blocking is skipped there while gitleaks/secret scanning remains active. This makes the global hook policy match the Oracle `~/openclaw -> ~/repos/gh/openclaw-config` checkout without requiring a per-repo `.git-hooks-mode` override.

### Docs

* **gogcli 스킬을 upstream 서피스로 전면 재작성.** `SKILL.md`를 `steipete/gogcli` 기준으로 갱신했다: `{baseDir}/gog`(깨진 번들 참조) → 글로벌 `gog` 호출, Search Console의 positional `siteUrl`·`--from/--to`·`gsc` 별칭 등 upstream 문법 반영. **Maps 섹션**(API-key 인증 `places_api_key`; `places`는 서브커맨드인 반면 directions/distance/reverse는 플래그를 받는 함정; 광역지오코딩 driving `ZERO_RESULTS` caveat)과 **YouTube 섹션**(`youtube` OAuth 스코프; group→leaf 서브커맨드; search query는 positional)을 추가하고, Other-services 나열에서 `maps`를 뺐다.

## v2026.7.1 — co-owned settings merge

### Config

* **Co-owned settings are now keyset-merged instead of symlinked.** `run.sh setup:links` now breaks legacy `~/.pi/agent/settings.json` symlinks into real live files and merges `pi/settings*.json` with **existing-wins** semantics, matching the Claude settings path. This keeps pi runtime-owned `lastChangelogVersion` out of the repo while preserving it in the live file, and applies the same co-owner model to server/workstation Claude settings. Divergence warnings now compare fragment leaves explicitly, including `false`, `null`, nested values, and arrays.

* **Workflow toggles and model labels refreshed.** Claude settings fragments now disable workflow triggers explicitly; docs/skills/test fixtures moved active examples to Claude Opus 4.8, Claude Sonnet 5, and GPT-5.5 where applicable. `scripts/pi-entwurf.sh` now starts GPT-5.5, and the Telegram bot table was normalized to a four-column shape.

## v2026.6.30 — entwurf 릴리즈 싱크: skills-home + 시험소 포지셔닝

### Positioning (entwurf 릴리즈 싱크)

* **목적 전환 문서화 — agent-config = 스킬 SSOT + entwurf 시험소(proving ground).** entwurf가 `v0.12+`에서 garden-citizen dispatch substrate(`@junghanacs/entwurf`, 구 `pi-shell-acp` 은퇴)로 릴리즈되며 **모든 하네스 통합 설정·에이전트 통합관리의 강한 본체**가 됨에 따라, agent-config의 포지셔닝을 "co-equal pair"에서 **스킬 홈 + 시험소(인큐베이터)**로 재정렬했다. 하네스 config/hook/wiring은 여기서 먼저 담금질하고 몇 주 soak-test 한 뒤 깨끗하면 entwurf로 승격한다 — 검증 안 된 설정을 곧장 entwurf로 보내면 본체가 약해지므로 churn은 agent-config이 흡수한다. README 오프닝의 pi-centric "bridge layer that connects pi to…" 옛 설명을 제거했고, `ROADMAP.md [2026-06-30] purpose shift` 항목 신규, `AGENTS.md` 정체성에 "entwurf의 시험소이자 스킬 관리소" bullet을 추가했다. 방향 SSOT: `ROADMAP.md`.

### Fixed

* **git-hooks 시크릿 스캔이 모든 repo에서 죽어 있던 것 복구.** `_scan.sh`가 deprecated된 `gitleaks detect --source=-`를 호출하는데, gitleaks 8.x는 `-`를 존재하지 않는 파일 경로(`lstat -`)로 취급해 **0바이트만 스캔하고 항상 "no leaks"**를 반환했다 — gitleaks 시크릿 안전망이 strict/loose 양쪽 모두에서 조용히 무력화돼 있었다(identity-term/secretlint 레이어는 별개라 영향 없음). `gitleaks stdin` 서브커맨드로 교체해 파이프 diff를 실제로 읽고 발견 시 exit 1 하도록 고쳤다. 검증: `sk-ant` 고엔트로피 키가 strict·loose 양쪽에서 정상 차단, 일반 코드·identity-term-only(loose)는 통과하는 5케이스 매트릭스 통과.

### Added

* **`autholog` raw intake mend 스킬.** 링크드인·페이스북·텔레그램 날것을 `~/org/notes`의 기존 빈방/outdated 방에 원문(quote 보존) + 해설본으로 승격하는 ROSSE/autholog 수선 워크플로.

### Docs

* **`emacs` 스킬 — add-link hang 주의 + issue #9 gotchas 보강.** `agent-denote-add-link` nil 인자 hang 노트와 관련 gotcha를 추가했다.

### Notes

* `pi/settings.json` `lastChangelogVersion` → `0.80.2` (pi-runtime 자체 changelog ack; agent-config 릴리즈와 무관).

## v2026.6.23 — pi-shell-acp → entwurf 컨슈머 cutover

### entwurf rename (consumer cutover)

* **`pi-shell-acp` → `entwurf` 전면 cutover (23 files).** owning repo가 `pi-shell-acp`를 `entwurf`로 rename(코드 S1~S3 + repo/dir/remote)함에 따라, reference consumer인 이 repo의 모든 소비 면을 entwurf로 절단했다. workstation(`pi/settings.json`·`antigravity/mcp_config.json`·`codex/config.toml`) + server(`pi/settings.server.json`·`antigravity/mcp_config.server.json`·`claude/settings.server.json`) 양쪽에서: provider 키 `piShellAcpProvider`→`entwurfProvider`, MCP bridge 서버명/경로 `pi-tools-bridge`→`entwurf-bridge`(tool id `mcp__pi-tools-bridge__*`→`mcp__entwurf-bridge__*`), 로컬 클론 경로 `~/repos/gh/pi-shell-acp`→`~/repos/gh/entwurf`, install spec `git:github.com/junghan0611/pi-shell-acp`→`…/entwurf`, meta-bridge `.assembled` 경로를 일괄 전환. `run.sh`의 자체 셸 변수(`PI_SHELL_ACP_{DIR,INSTALL_SPEC,TRACKING_REF}`→`ENTWURF_{REPO_DIR,INSTALL_SPEC,TRACKING_REF}` — `ENTWURF_DIR` 의미충돌 회피로 `REPO_DIR`)와 함수(`pi_shell_acp_dir`→`entwurf_repo_dir`)도 정리. KEEP 토큰(`pi-telegram`·`pi-extensions`·`pi-mono`·`pi-coding-agent`·`pi-tui`·`PI_KEY`·`PI_SETTINGS`·`PI_SKIP_SKILLS`·`PI_ENTWURF_BOT_TOKEN`(텔레그램 봇))은 불변, `CHANGELOG.md` 0.x 역사 섹션도 보존.

* **`session-recap` historical dual-accept (cutover 정렬).** 과거 세션 transcript는 `provider:"pi-shell-acp"`로 영구 기록돼 있어, `session-recap.py`의 ACP 하네스 감지를 `entwurf` + `pi-shell-acp` 양쪽 수용으로 바꿔 옛 세션 recall을 유지한다. 런타임은 entwurf로 결별(cutover)하되 immutable 과거 데이터는 계속 읽는 consumer 측 historical-reader 정책. `entwurf-peek.py`(live 세션)·`test-discovery.py`(테스트)는 dual-accept 불필요라 전면 entwurf.

### Fixes (baseline 이후)

* **`session-recap` pi harness recall filter.** `--harness gpt|acp` 필터를 추가해 같은 하네스의 직전 세션을 정확히 떠올린다(`gpt`=pi native OpenAI/Codex, `acp`=entwurf Claude). `/recall`이 이 필터를 태운다.

* **`session-recap` size 필터 순서 수정.** `--min-kb` 가 `--skip` 보다 먼저 돌아 작은 현재 세션이 먼저 탈락 → `--skip 1` 이 실제 최신 세션을 떨궈 stale recap을 내던 버그를 고침. 구조 필터(tmp/garden-native명) → skip(full mtime 정렬) → `--min-kb`(생존자) 순으로 재배열.

## v2026.6.19-fix.1 — injection-strip 하드닝

* **Injection-strip hardening across injected skill shell snippets.** `v2026.6.19`를 실제로 컷하던 중, SKILL.md/command `.md` 안의 쉘 스니펫이 에이전트 컨텍스트로 주입될 때 하네스가 **bare `$N` 위치 파라미터**(`$1`/`$2`…)를 빈 문자열로 strip한다는 걸 발견(`${...}`/`$(...)`/`$word`는 생존). 깨진 곳을 전수 수정: `tag-release`의 CHANGELOG heading 체크를 `awk '$1=="##" && $2==tag'` → line-anchored `grep -qE "^## $TAG([[:space:]]|$)"`로 교체(`### `/줄 중간/탭 suffix 오탐까지 차단), `emacs`·`agenda`·`/mend`의 `ec()` emacsclient 헬퍼를 `"$1"` → `"${1}"`로 교체. `.sh`/`.py` 스크립트는 직접 실행이라 무관. GPT 공동검토(`20260619T124915-a4a02a`)로 grep 오탐과 stale 카운트 지적 반영.

* **`session-recap` Claude nested-scan parity.** andenken `scanClaudeDir`와 정합하도록 claude 세션을 top-level + UUID 하위폴더(session-id 폴더)까지 스캔하고 `subagents` 폴더는 제외. 현재 임계 초과 nested 파일은 0이라 동작 변화는 없지만 "인덱서와 정합" 주장을 코드로 맞춤.

## v2026.6.19 — Plane 이관 스킬 + 세션 코퍼스 정렬

### Skills / commands

* **New `plane` skill — self-hosted Plane(프로젝트 관리, Jira/Confluence 대체) REST 워크벤치 + Atlassian→Plane 이관 도구.** stdlib-only(의존성 0) 클라이언트로 프로젝트/work item/사이클/모듈/코멘트/멤버/상태/라벨 CRUD를 덮고, `jira_to_plane`(external_id·created_at backdate·created_by·2-pass parent·429 retry), `confluence_to_md`(Confluence 스페이스 → Markdown 트리), `md_to_plane_pages`, 그리고 `migrate_all` 오케스트레이터로 전량 풀(pull)을 묶는다. urllib 기본 UA가 Cloudflare 1010에 막히던 문제와 Confluence 스페이스 목록이 body-expand 25-cap에서 잘리던 페이지네이션 버그를 수정. **1차 이관 실측**: Jira work items 2,316건 / 10 프로젝트 / 실패 0; 문서(pages) 이관은 s3i에서 진행(핸드오프는 `NEXT--plane-migration.md`).

* **New `next-handoff` skill — NEXT 습관을 tag-release와 분리.** 세션 종료/중단 때 `NEXT.md`를 부트 섹터로 조이는 습관용 호출면. `tag-release`는 CHANGELOG/tag 의식으로 떼어내 명시 요청 때만 읽도록 경계를 박았다. 실제 사례(bridge infra / vendor SDK handoff)를 반영한 `Stem + detour mode` — 줄기(stem)·detour·return condition을 명시해 detour가 줄기를 대체하지 않게 한다.

* **New `/mend` command — 가든 노트 형식 일관성 수선 워크플로.** 기존 `~/org/` 노트를 PROTOCOL canonical shape에 맞추는 의식(섹션 통일·얼굴 정비·denote front-matter rename·ID/역링크/히스토리 보존).

* **`session-recap` corpus filters aligned with andenken `session-indexer.ts` (0d4432b).** recap이 실제 작업 세션만 떠올리도록 tmp/probe 프로젝트 디렉토리 제외, 300KB 이하 세션 제외(`size > MIN`, `--min-kb 0` 탈출구), pi는 garden-native 파일명(`_YYYYMMDDTHHMMSS-<6hex>`)만(구형 `_uuid`/`_delegate`/`_entwurf` 제외, claude는 항상 UUID라 면제). 기본 `--source`를 하네스-매칭(Claude Code=claude, 그 외 pi)으로 바꿔 같은 하네스의 직전 세션이 잡힌다. andenken 인덱서와 동일 path set으로 좁혀짐을 검증(절대 카운트는 라이브 세션이 300KB 임계를 넘으며 변동하므로 박지 않는다).

* **`jiracli` gained Confluence 페이지 생성/갱신/삭제** via `confluence_publish.py`.

* **`bibcli` skill leads with `save --sync --json`** as the one-shot citation recovery path.

### Identity / docs

* **Session End Protocol rewritten in English + per-lane `NEXT--<branch>.md` rule.** main은 branch-lane NEXT 파일을 들고 가지 않으며, 브랜치 종료 전 promote 후 삭제하는 규칙을 명문화. 글로벌 instructions도 압축(condense).

* **`tag-release` skill streamlined** — NEXT → CHANGELOG CalVer snapshot 흐름을 정리.

### Config / fixes

* **Server pi-shell-acp now points at the local v2 repo** instead of the git install, with meta-bridge plugin + keyset registered in server settings; `lastChangelogVersion` bumped to 0.79.6.

* **Fix — `go-to-bed` quiet hours shortened to 5am.**

## v2026.6.6 — 심볼릭 링크가 지우던 남의 설정, 가든 아이디로 모인 주소

* **`~/.claude/settings.json` is no longer symlinked on workstations — it is merged.** The live file is co-owned with pi-shell-acp's meta-bridge installer (disjoint keysets), and a symlink is whole-file ownership: the next writer's atomic rename silently clobbers the other side, which is why a stale meta-bridge block kept resurfacing as a dirty working tree. `run.sh setup` now injects only the agent-config keyset via a new `merge_settings` helper (`jq` `existing * fragment` — recursive object merge, array replace, legacy symlink auto-dereferenced, atomic write, idempotent). The former `claude/settings.json` is renamed to `claude/settings.fragment.json` and carries agent-config keys only. Server devices have no meta-bridge, so they stay a single-owner symlink to `claude/settings.server.json`.

* **`permissions.allow`/`deny` ceded to pi-shell-acp as single owner.** Both repos previously set the same permission arrays; the values happened to be identical, masking a keyset-owner violation that would have drifted the moment either side added one entry (the other's setup would array-replace it back). The fragment is now fully disjoint from pi-shell-acp's owned keyset (SSOT: `~/.claude/pi-shell-acp.install-state.json`) — agent-config sets only `hooks` / `language` / 개인취향 scalars (`editorMode`, `preferredNotifChannel`, `agentPushNotifEnabled`, `effortLevel`, `voiceEnabled`, `autoUpdates`) / `enabledPlugins.*@claude-plugins-official`. single-driver tool-limit policy (permissions + B-lite scalars + `statusLine` + meta wiring) is pi-shell-acp's to own and verify via its install/uninstall/doctor.

* **Entwurf coexistence docs reframed around the garden id as the single universal address.** `AGENTS.md` and `home/AGENTS.md` no longer carry a replyable/non-replyable split by backend. Every native session (pi / ACP / Claude Code / Codex / Gemini / Antigravity) becomes a garden citizen via the meta-bridge `SessionStart` hook — a meta-record + mailbox keyed by a garden id, the one address layer above every backend. Cross-session `entwurf_send`/receive runs host-to-host by garden id (doorbell → `entwurf_inbox_read`) with no pi or ACP required on either side; verified by a live host-to-host round-trip. The "Asymmetric Mitsein" sections become "Mitsein (garden-id)".

* **Added the `agent-config` 담당자 skill.** Operating-surface knowledge for spreading skills/identity/alignment across every harness (pi / pi-shell-acp Claude / Claude Code / OpenCode / Codex / Gemini / Antigravity) — the shovel knowledge `AGENTS.md` and `run.sh` do not hold (new-device setup, "my skill isn't showing", `.bak` traps, binary-from-sibling-repo pattern, git-hooks safety wall). Shared to pi via `.pi/settings.json`.

* **`entwurf-peek` now does garden-native session discovery** aligned with pi-shell-acp 0.9.0, and drops the dead `entwurf-`/`delegate-` id-prefix strip.

* **`slack-latest` gained bot-aware channel history.**

* **`forge` skill docs** — documented `git-credential-forge` install, added `close`/`reopen` to the verb table, and noted that `bin/forge` self-sources `~/.env.local`.

* **Fix — `git-hooks` scans only new-to-remote commits on a new-ref push,** instead of treating an entire new branch's history as freshly "added" lines.

## v2026.6.1 — Antigravity·Codex에도 같은 다리를 놓다

* **Claude Code direct surface now carries pi-style emacs keybindings.** `claude/keybindings.json` mirrors the gaps `pi/keybindings.json` covers that Claude Code actually exposes as configurable actions: `shift+enter` → newline and `ctrl+/` → undo in the Chat context, plus `ctrl+n`/`ctrl+p` → autocomplete next/previous alongside the existing `alt+j`/`alt+k`. The remaining emacs motions (`ctrl+a/e/b/f/k/u/w/d`, word/line ops, yank) are already built into Claude Code's readline-style input and are not re-exposed as rebindable actions, so only the deltas are added here.

* **Dropped the disabled `atlassian` Claude plugin from the managed set.** It was installed at `local` scope (projectPath `/home/junghan`) while `enabledPlugins` carried it as `false`, which left `/plugin` reporting "enabled in project settings but isn't installed here" and made the TUI/CLI uninstall fail with a scope mismatch (project/user said "use local", local said "not installed"). Resolved by running `claude plugin uninstall atlassian@claude-plugins-official --scope local` from the `/home/junghan` project dir, dropping the stale `enabledPlugins` line in `claude/settings.json`, removing the two `disabledMcpServers` references in `~/.claude.json`, and deleting the plugin cache. Company Jira stays on the `jiracli` skill, so no capability is lost.

* **Antigravity direct harness surface is now wired alongside Gemini legacy.** `run.sh setup` now links the shared skills SSOT into `~/.gemini/antigravity-cli/skills/`, manages repo-owned direct-harness settings via `antigravity/settings.json` → `~/.gemini/antigravity-cli/settings.json` (including the custom statusline script path), and manages a dedicated MCP profile for `agy` direct mode via `antigravity/mcp_config*.json` → `~/.gemini/antigravity-cli/mcp_config.json`. Because the current live binary still probes `~/.gemini/config/mcp_config.json` during MCP discovery/migration, setup also points that runtime-compat path at the same SSOT. Consumer effect: Antigravity direct mode now participates in this repo's multi-harness surface with the same skill set and `pi-tools-bridge` MCP entry, without waiting on any hypothetical ACP-carrier support from `agy` itself. The older `~/.gemini/settings.json` / `~/.gemini/skills/` Gemini CLI path remains in place as a legacy lane during the migration window.

* **Codex direct mode now has the same bridge dignity.** `codex/config.toml` now includes a repo-managed `pi-tools-bridge` stdio MCP registration, closing the last obvious direct-harness asymmetry after Antigravity was wired. Local verification: `codex doctor` now reports `MCP servers 1` and `codex mcp list` shows `pi-tools-bridge` enabled.

* **Selected command prompts now have skill-form wrappers for harnesses without native command-file surfaces.** First prototypes landed as `skills/command-recall/` and `skills/command-glgimage/`. This keeps `commands/` as the canonical SSOT for pi / Claude while giving Antigravity and Codex a path to use the same rituals through skills instead of duplicating a second prompt system. `glg-image` is intentionally routed to prefer native image generation on subscription-backed harnesses when available.

* **Global commit/push safety rail — identity terms + secrets.** New SSOT at `git-hooks/` wired via `core.hooksPath` (set in nixos-config `users/junghan/modules/shell.nix`, immediate activation via `./run.sh setup:git-hooks` which writes the same value to `~/.gitconfig`). On every `git commit` / `git push`, the hook scans **added lines** in the diff (gitleaks-style, pre-existing content grandfathered) and **blocks** when it sees identity terms (real names, company terms, GitHub handle variants `hejdev[0-9]*`) in public repos under `github.com/junghan0611/*` or `github.com/junghanacs/*`, or secrets (Anthropic/OpenAI/Google/Groq/HuggingFace/GitHub/Slack/Telegram/Discord keys, AWS IDs, PEM private keys) in any repo. Mode auto-detected from `origin` URL; per-repo override `<repo>/.git-hooks-mode` (`strict|loose|off`). After scanning, the hook chains to repo-local `.git/hooks/<name>` or `.husky/<name>` so husky-using repos keep working. Bypass `AGENT_ALLOW_UNSAFE_COMMIT=1` is **GLG-only**; the agent rule is documented in `~/AGENTS.md § Global Commit/Push Safety Rail`. `gitleaks` is added to `users/junghan/modules/development/default.nix` for real secret detection; if missing, the hook falls back to a small built-in pattern set covering the most dangerous key shapes. This closes the recurring "agent committed a real name / company term to a public repo, now we need `git push --force` to repair" failure mode that motivated `notes/change-text.sh` and `notes/.gitleaks.toml` and generalizes the protection to every repo on the machine. The rail is explicitly forward-only — what is already in tracked history is grandfathered and not chased.

* **Removed dead `--session-control` extension and its `send_to_session` / `list_sessions` tools** (`pi-extensions/control.ts`, 1,809 lines). Background: the extension predates pi-shell-acp's `entwurf-control.ts` (`~/.pi/entwurf-control/` socket + `--entwurf-control` flag, `entwurf_send` / `entwurf_peers` tools) and was kept around historically (CHANGELOG `0.4.x` § "intentionally retains its alias surface") as an `~/.pi/session-control/` socket variant. In practice the socket dir was empty across devices, no external consumer referenced it (doomemacs-config, pi-shell-acp, pi-tools-bridge, mcp/session-bridge all grep clean), and because `package.json` § `pi.extensions: ["./pi-extensions"]` autoloads the whole directory the dead extension still injected `send_to_session` / `list_sessions` into every LLM's tool schema — which is how those names kept showing up as confused stand-ins for `entwurf_send` / `entwurf_peers` in live sessions. Removing the file removes the schema, which removes the confusion. Independent of pi-shell-acp's `entwurf-control.ts` (separate socket + flag, untouched). README's `pi --session-control` shell alias and the now-redundant "Naming rule" guidance in `AGENTS.md` / `home/AGENTS.md` are dropped in the same commit. The `~/.pi/session-control/` empty dir is rmdir'd locally — other devices will simply stop creating it.

* **Oracle/OpenClaw prerelease install path now tracks pi-shell-acp latest `main`.** Server-mode `pi/settings.server.json` now installs `git:github.com/junghan0611/pi-shell-acp` without the `@v0.5.0` tag, and `run.sh setup` force-refreshes the pi-managed checkout to `origin/main` before running `pnpm install`. This is intentional only for the 0.6.0 prerelease / Oracle validation window: OpenClaw plugin commits live after the v0.5.0 release while upstream `package.json#version` still reads `0.5.0`, so git commit is the authority. Restore tagged mode when the next stable pi-shell-acp release lands.

## 0.5.0

* Pinned pi-shell-acp to `v0.5.0` in the consumer install path (`package.json` + `pi/settings.server.json` + `run.sh`). This is the largest single bump of the 0.4.x → 0.5.0 transition: the upstream release contains both the **session model lock** (anchored sessions refuse mid-life model switches) and the **0.5.0 declaration that the bridge does not implement compaction** (backend-native compaction is now always allowed, pi-side compaction blocked by default, legacy `PI_SHELL_ACP_ALLOW_COMPACTION=1` fail-fast at spawn intent). Full upstream changelog: <https://github.com/junghan0611/pi-shell-acp/releases/tag/v0.5.0>.
* **Session model lock — consumer posture** (upstream two-layer guard: `pi-extensions/model-lock.ts` + `ensureBridgeSession`). Once a pi-shell-acp session is *anchored* (`agent_start`, resume/fork, reload with messages, or startup with existing messages), any model switch that touches the pi-shell-acp provider is reverted by the extension and refused at the bridge with `ModelSwitchLockedError` carrying `outcome=locked`. Pre-anchor selection — CLI `--model`, pre-turn model selector, fresh new sessions before the first prompt — remains free. Resume/fork lock immediately. Native-to-native is unaffected. **Consumer impact**: the previous "switch model mid-session and the bridge silently respawns" behavior is gone — operators (and our slash commands) must now open a new pi session for a different model once the session is anchored. The `model_change` line in pi JSONL may show the attempted `X → Y → X` revert pattern; this is the extension-side revert and is transcript-dirty by design (upstream notes that a fully transcript-clean refusal would need a pi-core preflight hook that pi-shell-acp intentionally does not patch). Tooling that grepped for `outcome=respawn` must look for `outcome=locked` instead; the legacy value is gone and any fresh occurrence is a regression signal.
* **Bridge compaction policy declaration — consumer posture.** The 0.4.x debt where the bridge shipped `DISABLE_AUTO_COMPACT=1` / `DISABLE_COMPACT=1` (Claude) and `-c model_auto_compact_token_limit=9223372036854775807` (Codex) at spawn time is paid back. As of 0.5.0 the bridge ships **no** backend-side compaction knobs and surfaces no backend-specific compaction names; ACP backends compact natively and the pi session survives that. Two consumer-visible knobs:
  * `PI_SHELL_ACP_ALLOW_PI_COMPACTION=1` — opt back into pi-side compaction (default: blocked, because pi-side summary does not reduce the backend transcript and silently desynchronizes pi JSONL from the backend's persisted state).
  * `PI_SHELL_ACP_ALLOW_COMPACTION=1` — legacy single knob, **fail-fast at spawn intent**. The error message names the new key, so an old `.envrc` will surface loudly rather than silently bypassing the new policy.
  Operationally this means: GLG-direct `/compact` on a pi-shell-acp session is a no-op-with-message by default and we accept that; if a specific backend's auto-compaction needs altering, configure that backend through its own native interface — we do not surface backend-specific knobs in this repo's docs/skills either, matching the upstream maintainer-cleanup thesis (knowing the names is itself an inconsistency with the bridge boundary; the upstream CHANGELOG is the restoration source if we ever need to reintroduce per-backend guard awareness for a regression test). Verified end-to-end upstream against Claude Sonnet (organic + explicit `/compact`) and Codex GPT-5.4 (cheap lowered-threshold stand-in + real 244k → 84k native-window saturation, sentinel preserved). Gemini axis closed as an *honest ACP asymmetry, not a pass* — native Gemini CLI has `/compress` (alias `/compact`, `/summarize`) but Gemini ACP does not register it; organic `ChatCompressed` events are dropped silently by the ACP session switch and pressure ultimately surfaces as `stopReason: 'max_tokens'`. Operator-facing UX at `max_tokens`: "Gemini ACP reached context pressure; native CLI has `/compress` but ACP does not expose it here. Start a fresh session or reduce context."
* **`/recap` upgrade — multi-axis context hydration.** `commands/recap.md` is no longer a thin previous-session helper. It now drives `session-recap` → semantic-memory two-step (meta query → extracted-terms query) → `knowledge_search` (md axis) → `day-query` → journal `§` / llmlog markers, and forces the answer to declare which axes were seen and which were not, under the no-compact / no-raw-JSONL token discipline. `skills/session-recap/SKILL.md` is reframed as the low-level extractor and points multi-axis recall to `/recap`. The 2026-05-08 derivation history (v1 → 2026-04-28 agent-recall / prompt-spine note → 2026-05-03 split candidate → v2 multi-axis recall) and the raw evidence log (`session-recap` agent-config / pi-shell-acp, semantic-memory two-step, `knowledge_search`, `gitcli day --summary`, `denotecli day`, `lifetract`, calendar) live as a Denote llmlog note (`~/org/llmlog/20260508T090911--recap-v2-다축-맥락-복원-codex-가-남긴-raw-evidence__agent_llmlog_memory_recap_session.org`), not as an in-repo `docs/` file — recap is a resident-side memory workflow; this repo carries the command and the skill, not the working evidence.
* **Slash commands wired across surfaces.** `/recap`, `/boom`, `/scaleplay`, … are now installed into Claude Code direct mode (`~/.claude/commands/`) and the Claude plugin namespace (`~/.pi/agent/claude-plugin/commands/`), in addition to the existing pi-prompts surface (`~/.pi/agent/prompts/`). Codex and Gemini are intentionally omitted — Codex has no user-defined slash surface, Gemini would require a `.toml` format conversion. Verified the pi-prompts route end-to-end during /recap v2 work (multi-axis recall ran without a single raw JSONL read).
* **`semantic-memory` SKILL.md exposed on every surface, including pi-native.** `run.sh` no longer skips it via `PI_SKIP_SKILLS`. The andenken extension's `session_search` / `knowledge_search` registerTool is preserved on pi as a shortcut surface — same SSOT, two call shapes by design. Removes a long-standing surface asymmetry where pi-native callers couldn't reach a skill named `semantic-memory` even though every other backend could. Paired with this, `commands/recap.md` § Step 3 is rewritten capability-first: instead of naming a backend-specific tool (`session_search`), it lists the canonical skill name and a small surface-mapping table so any backend can pick the surface its schema actually exposes — stops the "tool name not in schema → silent workaround" failure mode that surfaced when Claude under pi-shell-acp tried to follow the old text literally.
* **`session-recap.py` `--chars` flag now honored.** Text output was hard-coded to a 200-char truncation regardless of the flag; the bug is fixed and `--chars` is the single knob now.
* **Runtime preference tuning.** `pi/settings.json`: `defaultModel` settled to `claude-sonnet-4-6` and `defaultThinkingLevel` settled to `medium` for the average session — opus/high stays reachable per turn when a heavier model is justified. `lastChangelogVersion` bumped to `0.74.0` earlier in the cycle. `codex/config.toml`: default model bumped `gpt-5.4 → gpt-5.5`, reasoning effort `high → medium`, and `~/repos/work/voscli` added to trusted projects. `claude/settings.json`: `model` field moved to the bottom of the JSON for consistent top-level ordering; value unchanged (still `opus`). These are runtime preferences, not bridge contract changes; recorded here so the cycle is auditable rather than landing as drive-by config drift.
* **`skills/voscli` rolled to v0.4b** — categorical anomaly (per-product/topic/joint + zero-baseline spikes + operating-hours-only scope) layered on top of v0.4a daily-totals anomaly (modified z-score). Surface change only; domain logic lives in `~/repos/work/voscli`.

## 0.4.17

* Pinned pi-shell-acp to `v0.4.17` in the consumer install path (`package.json` + `pi/settings.server.json` + `run.sh`).
* **Transcript-poison bridge mapping is now invalidated** (upstream [#12](https://github.com/junghan0611/pi-shell-acp/issues/12)). When a resumed/loaded session's prompt fails with an Anthropic transcript-validity 400 — the `cache_control cannot be set for empty text blocks` / `text content blocks must be non-empty` family — the persisted `pi:<sessionId>` → `acpSessionId` mapping is dropped before the next bootstrap. The poison failure is surfaced through `[pi-shell-acp:prompt-error] reason=transcript_poison`, and the subsequent bootstrap — even within the same CLI invocation — takes `path=new` instead of replaying the poisoned `acpSessionId`. Consumer impact: a session that hit the empty-text-block trap during a long-running 4-step delegate cycle (Understanding → Review → Execution → Final Review) no longer gets permanently wedged on the bridge side; the existing `resume → load → new` ladder recovers cleanly without a manual `pi:<sessionId>` purge. The bridge does not force a same-turn retry of its own — recovery is just the next prompt, which is the agent-config-preferred shape (no implicit retries, no silent fallbacks).
* **Cold `entwurf_resume` now treats the saved session header cwd as authority** (upstream cwd-authority portion of [#10](https://github.com/junghan0611/pi-shell-acp/issues/10)). Both `runEntwurfResumeSync` and the async `entwurf_resume` path fail fast when neither the saved header cwd nor an explicit `options.cwd` override is available, instead of silently falling back to the resumer's `process.cwd()`. This closes the cold-resume seam that 0.4.16 left open after fixing the same-process resume seam — together they remove the last hydration-loss path that the original [#9](https://github.com/junghan0611/pi-shell-acp/issues/9) report surfaced. Consumer impact for agent-config's cross-cwd Cross-Repo Work Loop: a resume issued from agent-config that targets a sibling sitting in `~/repos/gh/<other-repo>` will keep that sibling pinned to its original cwd unless we explicitly hand it a new cwd, so the responsibility chain (agent-config caller × delegate repo cwd) is structurally preserved rather than relying on the caller to remember to pass `cwd:`. The MCP/native `entwurf_resume` tool descriptions and `EntwurfResumeOptions.cwd` doc-comments are updated upstream to call out header-cwd authority explicitly; the explicit `cwd` override remains as a debug/migration escape hatch that may forfeit backend continuity, which is the right shape for our policy. The broader ontology RFC (peer handle, `contact_peer` verb, registry) stays parked — no consumer follow-up here beyond watching for cold-resume failures that now surface loudly instead of silently fanning out to the wrong cwd.

## 0.4.16

* Pinned pi-shell-acp to `v0.4.16` in the consumer install path (`package.json` + `pi/settings.server.json` + `run.sh`).
* **`entwurf_resume` cross-cwd hydration restored** (upstream [#9](https://github.com/junghan0611/pi-shell-acp/issues/9)). When the resume child spawns without an explicit cwd override, it now starts from the saved session header cwd and preserves the existing `pi:<sessionId>` → `acpSessionId` bridge record. Previously the ACP-routed resume could silently fall back to `newSession` and lose prior-turn memory. Consumer impact: agent-config's resume-driven 4-step delegate flow (Understanding → Review → Execution → Final Review) across distinct repo cwds is now reliable end-to-end. The same-session doomemacs-config delegate that ran during this consumer cycle (`task 5c92489e`: Step 1 in doomemacs-config cwd → Step 3 resume from agent-config cwd) exercised exactly this path before the consumer pin moved.
* **`verify-resume` Phase 2 cross-cwd smoke gate added upstream** (`scripts/cross-cwd-resume-smoke.ts`). Plants a sentinel in a spawned sibling, resumes from a different cwd through the MCP-shaped path, asserts recall, and captures child stderr through `PI_ENTWURF_CHILD_STDERR_LOG`. Upstream coverage only — agent-config does not have to run it — but the gate is what protects the #9 fix from silent regression on future releases.
* **`entwurf` demo GIF landed in upstream README** under `docs/assets/`, covering spawn / MCP `entwurf_resume` recall / live `entwurf_send`. Useful as visible evidence when a new consumer asks "what does the 4-step delegate flow actually look like".
* Upstream typecheck fence widened to a third `scripts/tsconfig.json` pass so strip-types verification scripts with explicit `.ts` imports are typechecked alongside the root and MCP configs. No consumer surface change; recorded here so the next pin sees the green-belt expanded.

## 0.4.15

* Pinned pi-shell-acp to `v0.4.15` in the consumer install path (`package.json` + `pi/settings.server.json` + `run.sh`).
* **0.5.0 direction realigned upstream.** pi-shell-acp's README / AGENTS / NEXT now agree that 0.5.0 is a **compaction guard split / backend-native compaction escape hatch**, not the previously documented "caller-supplied recap hint slot" or "compact → new-session handoff". agent-config's own `/recap` slash-command stays unaffected — that is a consumer-side multi-axis recap workflow, not a bridge-injected hint slot, and it does not depend on the retracted 0.5.0 framing. No CHANGELOG-level retraction needed here because earlier agent-config entries (0.4.6 / 0.4.7) only referenced the prior framing as upstream Roadmap text, never adopted it as a consumer contract.
* **`[entwurf sent →]` is now a first-class UI message on the ACP backends.** Upstream promotes the ACP `entwurf_send` success echo into a real `[entwurf sent →]` rendered message using an Armin-style custom-message + context-filter pattern, instead of leaving it as a tool-result blob. Claude, Codex, and Gemini are covered through their respective ACP payload shapes; MCP sends keep the MCP path and native sends keep native tool rendering. Consumer impact: operator-visible transcripts in pi-shell-acp ACP sessions now show paired `[entwurf received ⟵]` (from 0.4.14) / `[entwurf sent →]` (new in 0.4.15) framing for every cross-session message, with no who-said-what ambiguity. The `wants_reply` etiquette marker and the sender-envelope wiring from 0.4.14 stay as-is.
* **Echo leak into LLM context is closed.** When a pi-shell-acp session is started without `--entwurf-control`, the `[entwurf sent →]` echo previously had a path to leak into the LLM context window of an unrelated session. 0.4.15 prevents that leak; it also avoids the late-Gemini "empty sent box" symptom when the ACP tool arguments cannot be recovered after the fact. Consumer side: no action required — the fix is bridge-internal — but the symptom (random `[entwurf sent →]` blocks appearing in a session that never invoked `entwurf_send`) is the one to look for if anyone reports residue from older runs.
* **`entwurf_send` detection hardened across backends.** Tile titles and permission-result labels for `entwurf_send` differed between Claude / Codex / Gemini. 0.4.15 stops keying off backend-specific optionId substrings and uses ACP option `kind` instead, so the same send produces the same `[entwurf sent →]` render no matter which backend emitted it. Knocks out a class of regressions where one of the three backends would silently render the echo as a plain tool-result instead of the new first-class message.
* **`gpt-5.2` removed from active smoke / sentinel paths upstream.** Upstream now keys smoke and sentinel scripts off `gpt-5.4` everywhere; CHANGELOG / archived BASELINE rows that already reference `5.2` stay as history. agent-config side is already clean (`git grep "gpt-5\.2[^.0-9]?"` returns nothing in active config or skill bodies), so this release does not introduce a follow-up here — the policy-vs-default collapse landed back in 0.4.10.
* **`smoke-gemini` npm script added upstream.** Adds the missing third-backend entry next to the existing `smoke-claude` / `smoke-codex` shortcuts inside the pi-shell-acp dev tree, plus refreshes stale verification comments around triple-backend smoke and typecheck coverage. Consumer side does not run these directly — `./run.sh smoke-gemini /path/to/project` is the consumer-facing entry — but the npm shortcut closes a small dev-experience gap on the bridge side.
* **`session-messaging-smoke.sh` repaired for the 0.4.14 schema.** The 4-case messaging matrix (`mcp`, `slash`, `tool`, `cli`) had drifted out of sync with the 0.4.14 `sessionId`-only addressing + required-sender-envelope contract; 0.4.15 restores it as a self-contained smoke. This is a pi-shell-acp internal verification surface, not a consumer entry, but it's the canonical proof that the four `entwurf_send` invocation paths all converge on the same envelope/render shape.
* Oracle / server-mode consumer path stays the same: bump `PI_SHELL_ACP_VERSION` and run `./run.sh setup`. The same direct-git fallback (`git fetch --tags && git checkout v${PI_SHELL_ACP_VERSION} && pnpm install`) still covers the case where `pi install` reports success without refreshing the working tree.

## 0.4.14

* Pinned pi-shell-acp to `v0.4.14` in the consumer install path (`package.json` + `pi/settings.server.json` + `run.sh`).
* **Surface unification — one MCP server, five tools.** Upstream `v0.4.14` retracts the bundled `session-bridge` server. `pi-shell-acp` now ships only `pi-tools-bridge`, and that server owns the full cross-session surface across Claude, Codex, and Gemini. The bundled tool set is exactly five: `entwurf`, `entwurf_resume`, `entwurf_send`, `entwurf_peers`, `entwurf_self`. This is a release-surface retraction, not a history rewrite — older agent-config docs and CHANGELOG entries that mention the two-server / eight-tool shape stay as evidence of what 0.4.8–0.4.13 actually exposed.
* **`entwurf_self` is the new self-introspection surface.** Returns the active session envelope (`sessionId`, `agentId`, `cwd`, `timestamp`) plus the control-socket path, making a session's own identity objectively checkable through the same MCP surface that messaging uses. Consumer-side note: `home/AGENTS.md § Agent Orchestration` capability table currently lists four entwurf tools — adding the fifth row is a separate surface-doc commit, not bundled into this release pin.
* **Sender-envelope transparency on live peer messaging.** `entwurf_send` now defaults to including the sender envelope on MCP / slash-command / in-process tool paths; the receiver renders who sent the message, from which cwd, and when. `agentId` is single-field (`pi-shell-acp/<model>`) — school × model is one identity. Receiver/sender direction is visually unambiguous: `[entwurf received ⟵]` vs `[entwurf sent →]`. Startup one-shot CLI keeps sender info opt-in (`--entwurf-send-include-sender-info`) — short-lived sender processes do not advertise a reply path they cannot honor.
* **Structural `PI_SESSION_ID` / `PI_AGENT_ID` MCP env wiring.** Closes the live ACP failure where Codex/Gemini MCP children were not guaranteed to inherit the session envelope unless the env array was populated explicitly. The sender envelope no longer depends on ambient `process.env` timing — `index.ts` forwards `options.sessionId` structurally, `acp-bridge.ts` injects both env vars into the backend child and the `pi-tools-bridge` stdio MCP entry via `enrichMcpServersWithEnvelope()`.
* **`wants_reply` etiquette marker (was `reply_requested`).** Renamed and re-scoped from a transport contract into a human-conversation etiquette marker — no wait, no polling, no delivery tracking. Default flipped from `true` to `false`: most peer messages (notifications, handoff packets, status pings) leave it unset, and the receiver render shows the `(wants reply)` badge only when the sender explicitly opts in. `parseSenderInfo` keeps a legacy `reply_requested` fallback so pre-rename transcripts still render correctly. The receiving model is no longer told it is "obliged" to ack — that wording recreated a topology gate the carrier paragraph split in `pi-context-augment.ts` removed.
* **No topology gate in carrier — coordinated with `home/AGENTS.md`.** A topology fault in the previous session traced to the carrier prompt teaching three validation gates (GLG-vs-sibling identification, ownership transfer check, reroute procedure) before a receiver could execute. Upstream `pi-context-augment.ts:78` is now a single gate-free statement; agent-config's `home/AGENTS.md § Agent Orchestration` replaced its `Topology — GLG addressing assigns ownership` three-rule section with `No topology — transport- and source-agnostic execution` (one paragraph). The same conclusion now reaches every ACP session from two angles — global carrier (transport-neutral) and home-prepended AGENTS.md (consumer-side restated). A task is a task: execute what you receive regardless of transport (spawn/resume/send) or source (GLG or sibling). The only thing not done unilaterally is **forward** — escalate to GLG instead of pushing to a sibling.
* **Install/remove migration handles legacy `session-bridge` entries.** Upstream `./run.sh install` now writes only `pi-tools-bridge` and prunes the legacy bundled `session-bridge` entry from older installs when it matches the repo-managed launcher path. `pi/settings.reference.json` lists only `pi-tools-bridge`; the Gemini overlay's MCP allowlist narrows correspondingly to `mcp.allowed:["pi-tools-bridge"]`. Consumer-side: agent-config's `pi/settings.server.json` carries no `session-bridge` entry (verified — only `pi-tools-bridge` MCP server is configured), so the migration is a no-op here, but oracle / older devices that still hold a stale entry from earlier install runs will see it pruned automatically on next `./run.sh setup`.
* **Model-switch reuse path now respawns.** Reuse-path model mismatch no longer attempts in-place `unstable_setSessionModel`. Doing so would leave the already-spawned MCP child broadcasting stale `PI_AGENT_ID`. 0.4.14 therefore requires `path=reuse outcome=respawn fallback=new_session reason=pi_agent_id_env_requires_respawn`, followed by a fresh bridge spawn. Bootstrap enforcement after a fresh spawn is unchanged. Consumer-facing impact: model swaps inside a saved session now incur a respawn cost rather than silently propagating a stale identity to the bridge — the right tradeoff (correctness over speed) for an identity-bearing surface.
* Oracle / server-mode consumer path stays the same: bump `PI_SHELL_ACP_VERSION` and run `./run.sh setup`. The same direct-git fallback (`git fetch --tags && git checkout v${PI_SHELL_ACP_VERSION} && pnpm install`) still covers the case where `pi install` reports success without refreshing the working tree.

## 0.4.13

* Pinned pi-shell-acp to `v0.4.13` in the consumer install path (`package.json` + `pi/settings.server.json` + `run.sh`).
* Upstream `v0.4.13` formalizes the Claude `skillPlugins` install surface: malformed plugin roots now fail fast at settings parse time, `README` gains a first-class `Custom Skills` section plus a self-contained `pi/skill-plugin-example/`, and the reference-consumer link no longer routes careful readers into agent-config's `~/.pi/agent/claude-plugin/` layout as if it were a bridge contract.
* agent-config follows that ownership correction by lowering its own tone around the local Claude plugin farm: this repo now describes `~/.pi/agent/claude-plugin/` as **our** operating layout built by `run.sh setup`, while upstream pi-shell-acp remains the authority for plugin shape, install guidance, and fail-fast validation.
* Oracle / server-mode consumer path stays the same: bump `PI_SHELL_ACP_VERSION` and run `./run.sh setup`. The same direct-git fallback (`git fetch --tags && git checkout v${PI_SHELL_ACP_VERSION} && pnpm install`) still covers the case where `pi install` reports success without refreshing the working tree.

## 0.4.12

* Pinned pi-shell-acp to `v0.4.12` in the consumer install path (`package.json` + `pi/settings.server.json` + `run.sh`).
* v0.4.12 fixes the **Entwurf registry recovery** regression that surfaced on oracle: `loadEntwurfTargets()` is no longer poisoned by a cached `EntwurfRegistryError` after the first missing/stale-registry failure. Registry caching is now positive-only with `mtime`-based invalidation, so repairing `~/.pi/agent/entwurf-targets.json` takes effect on the next call without restarting the running Gemini/MCP process.
* Upstream install policy for `~/.pi/agent/entwurf-targets.json` is now fail-fast instead of silently preserving drift. A stale regular file or wrong symlink now stops `install` / `setup` with an explicit repair path (`./run.sh setup:links --force` or `PI_ENTWURF_TARGETS_PATH=...`) instead of letting the breakage leak later as a sentinel or live `entwurf` failure.
* `./run.sh setup:links [--force]` now exists upstream as a focused repair path for the target registry. This closes the previous guidance gap where the `EntwurfRegistryError` told operators to run `setup:links` even though that subcommand did not exist on the pi-shell-acp side.
* Consumer-side note: agent-config's own `run.sh` already relinks `~/.pi/agent/entwurf-targets.json` to the installed package registry during setup (commit `d9b518a`). With v0.4.12 upstream, the resident-side relink and the bridge-side fail-fast / recovery semantics now align, so the oracle class of drift should be caught earlier and recover cleanly if repaired in-session.

## 0.4.11

* Pinned pi-shell-acp to `v0.4.11` in the consumer install path (`package.json` + `pi/settings.server.json` + `run.sh`).
* v0.4.11 restores **Gemini capability parity** on the ACP bridge surface: operator skills are visible again (`activate_skill` reopened, `skills.enabled: true`, `skills` passthrough restored), Gemini now advertises the same `mcp_pi-tools-bridge_*` / `mcp_session-bridge_*` callable schema entries as Claude and Codex, and invocation no longer dies at a generic admin-policy deny for bridge tools.
* The earlier "Gemini MCP function-schema advertise asymmetry" framing from 0.4.8 / 0.4.9 is retracted. The gap was not an unavoidable upstream Gemini property — it was overlay-induced on the bridge side (policy + settings + skill closure too tight). This matters on the consumer side because our capability-first docs (`~/AGENTS.md`, skill plugin farm, semantic-memory / entwurf guidance) can again describe Gemini as participating in the same skill/MCP dignity surface as the other ACP backends, with the remaining isolation boundary focused on operator memory/settings rather than tool visibility.
* Upstream verification widened accordingly: `check-bridge` now includes a Gemini line and validates both visibility and real `entwurf_send` invocation, while `check-backends` adds assertions for the reopened skills passthrough and the removal of the decorative `mcp.excluded:["*"]` entry. This closes the earlier evidence gap where Gemini regressions could ship without the standard bridge parity gate catching them.
* Oracle / server-mode consumer path stays the same: bump `PI_SHELL_ACP_VERSION` and run `./run.sh setup`. The same direct-git fallback (`git fetch --tags && git checkout v${PI_SHELL_ACP_VERSION} && pnpm install`) still covers the case where `pi install` reports success without refreshing the working tree.

## 0.4.10

* Pinned pi-shell-acp to `v0.4.10` in the consumer install path (`package.json` + `pi/settings.server.json` + `run.sh`).
* **Gemini curated surface narrowed to `gemini-3.1-pro-preview` only.** `gemini-3-flash-preview` is dropped from the curated ACP-routed entwurf target. 3.1 Pro is the subscription-backed high-quality Gemini ACP route — same path as before (gemini CLI binary as the ACP server), better self-reporting (Pro correctly reports Gemini's MCP asymmetry — MCP servers are not registered as model-visible function-schema entries, model routes through `run_shell_command`). Flash had hallucinated MCP tool visibility in baseline tests; Pro does not. The agent-config-side `skills/summarize/` openrouter route (`openrouter/google/gemini-3-flash-preview`) is unaffected — that's a different surface (cheap long-context summarization via openrouter, not pi-shell-acp ACP).
* **Codex entwurf target narrowed to `gpt-5.4` + `gpt-5.5` only.** Registry drops `gpt-5.2` (deprecated, near-retirement) and `gpt-5.4-mini` on both the native `openai-codex` and ACP-routed `pi-shell-acp` paths. `DEFAULT_ENTWURF_MODEL` upstream moved from `openai-codex/gpt-5.2` to `openai-codex/gpt-5.4`, so callers omitting the model field now land on the current preferred model instead of the deprecated default. This collapses the previous policy/code drift (resident `~/AGENTS.md` had instructed agents to pass `gpt-5.4` explicitly because the upstream default was still `5.2`) — the natural no-model default now matches policy. As a result, the `~/AGENTS.md § Entwurf model operating rule` block (5.4 instruction + 5.2 caution) is removed; the registry + upstream default are now the SSOT. `~/AGENTS.md § Model resolution` (still pointing at `pi/entwurf-targets.json` as SSOT) stays.
* **`/make-release` slash command hardened.** Step 4 release-note extraction switched from a fragile awk range expression to a small Python block keyed by `VERSION="$ARGUMENTS"`. Earlier slash-command release runs intermittently produced empty `--notes-file` output even with a valid `## <version> — YYYY-MM-DD` section; the Python rewrite makes the extraction deterministic. Consumer side (this repo) is unaffected — release process lives in pi-shell-acp's `.pi/prompts/make-release.md`.
* Oracle baseline test (taken right after v0.4.9 receive, validates v0.4.10 surface assumptions): four backends — Sonnet 4.6 / Codex gpt-5.4 / Gemini Flash / Gemini Pro 3.1 — answered the same Q-B0 / Q-B0-CARRIER / Q-L1 / Q-L3 probe. All four correctly identified their backend, native-tool surface, and MCP routing. The L4 carrier `GEMINI_SYSTEM_MD_CANARY_PISHELLACP_V1` appeared only on the Gemini sessions (per design — the canary name itself declares the backend). No `denied by admin policy` false positives on Claude / Codex when probing Gemini-named tools (`read_file` / `list_directory` / `glob` / `grep_search` are absent from those backends' schemas, not policy-blocked). Pro's self-report — "MCP/custom 도구들이 단 하나도 포함되어 있지 않습니다 ... 문서에 적혀 있다고 해서 도구가 존재하는 척(환각)하지 않습니다" — is the live evidence backing the 0.4.8 documented Gemini MCP asymmetry.
* **Known issue (Gemini × NixOS, not closable from agent-config side)**: Gemini's native `read_file` rejects NixOS home-manager symlinks with `Path not in workspace: ... resolves outside the allowed workspace directories`. Cause: home-manager dotfiles (`~/.bashrc`, `~/.gnupg/*.conf`, `~/.gtkrc-2.0`, most `~/.config/*`, etc. — 15+ at depth 2 alone) are symlinks to `/nix/store/...`, and Gemini CLI's path validator resolves the symlink before checking the workspace allowlist. Affects every NixOS device. Workaround: route through `run_shell_command "cat <path>"` instead of `read_file` (no symlink resolution). Fix candidate lives upstream in pi-shell-acp's gemini overlay (potentially adding `/nix/store/` to allowed dirs or disabling follow-symlinks); tracked separately, not blocking this release.
* Oracle / server-mode consumer path: `PI_SHELL_ACP_VERSION` bump + `./run.sh setup` continues to be sufficient. The same direct-git fallback (`git fetch --tags && git checkout v${PI_SHELL_ACP_VERSION} && pnpm install`) covers the case where `pi install` reports success without refreshing the working tree.

## 0.4.9

* Pinned pi-shell-acp to `v0.4.9` in the consumer install path (`package.json` + `pi/settings.server.json` + `run.sh`).
* v0.4.9 closes the **L5 — Memory containment** layer on the Gemini backend, the sixth and final channel of the surface-isolation matrix that 0.4.8 opened. pi-shell-acp is the canonical memory authority on the pi side (semantic-memory + Denote llmlog); no backend may run a parallel memory layer that survives across sessions. Claude (`CLAUDE_CONFIG_DIR` + `disallowedTools` + `skillPlugins:[]`) and Codex (`-c memories.{generate,use}_memories=false` + `history.persistence="none"` + `features.memories=false`) already enforce this — Gemini now matches.
  - `experimental.memoryV2:false` + `experimental.autoMemory:false` pinned in overlay `settings.json` (defense in depth — `GEMINI_SYSTEM_MD` already replaces the prompt body, but the explicit pin holds even if the override path ever breaks). Overlay closure widens 14 → 16 keys.
  - `<configDir>/{tmp,history,projects}/` swept at every spawn — any `tmp/<slug>/memory/MEMORY.md`, autoMemory inbox `.patch`, command history, or per-project content from a previous gemini session does not carry. Constant renamed `GEMINI_OVERLAY_EMPTY_DIRS` → `GEMINI_OVERLAY_SWEPT_DIRS` to reflect the stronger contract. Operator's native `~/.gemini/projects.json` continues to never flow through.
  - Root-level `<configDir>/GEMINI.md` and `<configDir>/MEMORY.md` swept by the existing stale-entry cleanup. Within-session `write_file` calls can still create them, but they cannot survive into the next session.
  - `check-backends` 124 → 134 assertions (memoryV2 / autoMemory keys + L5 sweep behaviour for pre-seeded files + engraving substitution defuse).
* **Engraving substitution defuse (gemini)**: recent gemini-cli walks the `GEMINI_SYSTEM_MD` override and rewrites `${AgentSkills}`, `${SubAgents}`, `${AvailableTools}`, and `${<toolName>_ToolName}` with runtime values. Same engravings land verbatim on Claude (`_meta.systemPrompt`) and Codex (`-c developer_instructions`), so any `${...}` literal inside an engraving (e.g. a shell example) was silently mutating Gemini-only. `defuseGeminiSubstitutions` slides the `$` and `{` apart with a zero-width space (U+200B) before writing `system.md` — every substitution regex misses, model still reads the same visual string. Restores cross-backend invariant that the same engraving is not interpolated differently per backend.
* **Backend dependency bumps**:
  - `@agentclientprotocol/claude-agent-acp` 0.31.4 → 0.32.0 (SDK pin stays at `0.21.0`, transitive `@anthropic-ai/claude-agent-sdk` 0.2.121 → 0.2.126). `_meta._claude/origin` may now appear on `usage_update` notifications for task-notification followups (autonomous work triggered by a system message rather than the user prompt) — bridge passes through unchanged.
  - `@zed-industries/codex-acp` 0.12.0 → 0.13.0 (Codex 0.124 → 0.128.0). codex-acp internals shifted to async `AuthManager` + `EnvironmentManager`; new `ThreadGoalUpdated` event is emitted as plain agent text. Mode IDs (`read-only` / `auto` / `full-access`) and `-c features.<key>=false` gating surface unchanged.
  - devDeps `@mariozechner/pi-{ai,coding-agent,tui}` 0.70.2 → 0.73.0. pi-mono 0.71.0 removed the built-in `gemini-cli` *provider*, not the `google` API source — `getModels("google")` still ships `gemini-3-flash-preview`, so `check-models` assertions hold.
* **Release process upgrade**: pi-shell-acp moved to a self-contained `/make-release <version>` slash command at `pi-shell-acp/.pi/prompts/make-release.md`, replacing the old `scripts/release.sh` + `--notes-from-tag` pattern that produced empty release bodies for v0.4.7 / v0.4.6 / v0.4.1 / v0.3.x. New flow: pre-flight gates (argument shape, working tree clean, tag-not-exist local+remote, CHANGELOG section present, package.json version match, `pnpm check`, gh auth target consistency, `git push --dry-run`) → tag → push → `pi:release:<repo>` agenda stamp pointing at `releases/tag/v<version>` → Python-based CHANGELOG section extraction → `gh release create --title "v<version>"` (title is fixed; theme lives in body's first H3) → `gh release view` verify → Google Chat notify → `/tmp` cleanup. Each bash block re-derives its variables (slash command shells are not guaranteed to share state). Consumer side (this repo) is unaffected — release process lives in pi-shell-acp.
* Oracle / server-mode consumer path: bumping `PI_SHELL_ACP_VERSION` and running `./run.sh setup` is sufficient. `setup_npm()` reads installed `package.json#version` and force-upgrades on drift, with the `git fetch --tags && git checkout v${PI_SHELL_ACP_VERSION} && pnpm install` fallback if `pi install` reports success without refreshing the working tree.

## 0.4.8

* Pinned pi-shell-acp to `v0.4.8` in the consumer install path (`package.json` + `pi/settings.server.json` + `run.sh`). 0.4.7 is folded into this bump — its single feature (`--emacs-agent-socket` / `PI_EMACS_AGENT_SOCKET`) was already adopted on the resident side, so agent-config jumps `0.4.6 → 0.4.8`.
* v0.4.8 adds **Gemini CLI (`gemini --acp`) as a third ACP backend.** The bridge picks Gemini back up after pi-mono v0.71.0 dropped its built-in Google provider. Operators can now set `backend: "gemini"` in `piShellAcpProvider` or pick `pi-shell-acp/gemini-3-flash-preview` (curated, registered in entwurf-targets with `explicitOnly: true`). Default agent-config settings stay on Claude — Gemini is opt-in per session.
* **Gemini surface isolation closed on five channels** (2026-05-03 baseline): native system body via `GEMINI_SYSTEM_MD = <overlay-home>/.gemini/system.md`, operator memory path via `GEMINI_CLI_HOME`, tool surface via `tools.core` 7-name allow + `--admin-policy` deny-all (defense in depth at registry and policy layers), `GEMINI.md` hierarchical discovery suppressed via sentinel `context.fileName` + `memoryBoundaryMarkers:[]`, MCP whitelist via `mcp.allowed: [pi-tools-bridge, session-bridge]` + `excluded:["*"]`. Carrier appends `GEMINI_SYSTEM_MD_CANARY_PISHELLACP_V1` for baseline operator verification.
* **Documented Gemini asymmetry**: Gemini ACP accepts MCP servers via `mcpServers` but does **not** register them as model-visible function-schema entries the way Claude and Codex do — the model routes MCP calls through `run_shell_command` instead. Operators on the gemini backend should not expect entwurf / semantic-memory tools to appear as `mcp__<server>__<tool>` function entries. This is a Gemini ACP surface property, not closable from the bridge overlay.
* 0.4.7 (folded in) added `--emacs-agent-socket <name>` and `PI_EMACS_AGENT_SOCKET` env propagation, plus folding the socket into the bridge config signature so terminal (`server`) and Emacs-internal (`pi`) sockets don't accidentally cross-contaminate child processes. agent-config's `ec()` helper already honors `PI_EMACS_AGENT_SOCKET` (commit `c743c9d`), so this only changes the upstream surface, not resident behaviour.
* Mitsein cross-reference cleanup landed on the bridge side too: pi-shell-acp/AGENTS.md's "Naming pair" line dropped the now-stale `agent-config/home/MITSEIN.md` link in favor of `defined in the resident's own knowledge base (cwd-scoped, not a global persona)`. The resident-side residency stamp moved to `~/sync/org/MITSEIN.md` in the Mitsein refactor (`f83a48f` / `7965c79` / `d53b37b`). Both sides now agree the persona is cwd-scoped, not global.
* Oracle / server-mode consumer path: bumping `PI_SHELL_ACP_VERSION` and running `./run.sh setup` is sufficient. `setup_npm()` reads installed `package.json#version`, force-upgrades on drift, and falls back to `git fetch --tags && git checkout v${PI_SHELL_ACP_VERSION} && pnpm install` if `pi install` reports success but the working tree didn't refresh. No manual intervention needed on oracle.

## 0.4.6

* Pinned pi-shell-acp to `v0.4.6` in the consumer install path (`pi/settings.server.json` + `run.sh`).
* v0.4.6 restores Hard Rule #2 (`resume > load > new`) on the resume path. Since SDK 0.20.0 promoted `resumeSession` out of the `unstable_*` namespace, every `unstable_resumeSession` call had been throwing `TypeError`, getting silently caught by the bootstrap fallback, and routing every session to `loadSession` instead — capability check still advertised resume but Hard Rule #2 was quietly violated. Consumer impact: long-running entwurf sessions (especially openclaw-style) now skip the full transcript replay that `loadSession` triggers and that the bridge discards under Hard Rule #8, so resume cost no longer scales with session length.
* SDK pins move forward: `@agentclientprotocol/claude-agent-acp` 0.31.0 → 0.31.4, `@agentclientprotocol/sdk` 0.20.0 → 0.21.0 (with `@anthropic-ai/claude-agent-sdk` 0.2.121 transitive). No consumer surface change — same MCP/tool shape.
* Internal hardening at the bridge that doesn't affect our settings but is worth recording for next-class-of-bug prevention: new static gate `./run.sh check-sdk-surface` (and `pnpm check-sdk-surface`) requires every `(connection as any)` cast in `acp-bridge.ts` to carry an `SDK_CAST_OK` (permanent gap) or `SDK_CAST_DEBT` (tracked) marker, wired into `pnpm check` and the husky pre-commit hook. Root tsconfig also flipped `strict: false → true`, surfacing 23 implicit-any executor callbacks plus one real `RpcResponse | null` narrowing bug that was being hidden. AGENTS.md gets Hard Rule #10 ("SDK surface calls must use the typed connection") so the fix is structural rather than vigilance-based.
* Verification still owed on this pin (not blocking the release): `./run.sh smoke-claude /path/to/project` should show `[pi-shell-acp:bootstrap] path=resume` in stderr where 0.4.5 was emitting `path=load`. Recording here so the evidence-level check doesn't get lost.

## 0.4.5

* Pinned pi-shell-acp to `v0.4.5` in the consumer install path (`pi/settings.server.json` + `run.sh`).
* v0.4.5 moves the heavy pi / `~/AGENTS.md` / `cwd/AGENTS.md` context off the subscription-sensitive system-prompt carrier and into a one-shot first-user augment, so ACP-backed Claude and Codex sessions regain full resident context without triggering Claude Code's large-custom-system-prompt billing path.
* Entwurf-spawned ACP sessions now keep the home context while de-duplicating project AGENTS that already arrived through `<project-context ...>` injection; consumer-side implication: our 담당자 pattern stays intact without repeating repo context.
* Capability/tool-name hygiene is clearer upstream: agents are told to treat the callable schema as the source of truth and not infer concrete tool names from AGENTS prose alone. This aligns with agent-config's capability-first docs introduced in this release.
* `prompts/engraving.md` is now an optional personal surface rather than the place where bridge operating context must fit; pi-shell-acp carries the bridge narrative separately.

## 0.4.1

* Pinned pi-shell-acp to `v0.4.1` in the consumer install path (`pi/settings.server.json` + `run.sh`).
* v0.4.1 closes a 0.3.0-era release blocker: `pi-extensions/entwurf.ts` and `pi-extensions/entwurf-control.ts` were never wired into `package.json`'s `pi.extensions` array, so `--entwurf-control` and `/entwurf*` slash commands silently failed to load and the MCP bridge's expected sockets at `~/.pi/entwurf-control/` were never created. Both extensions are now registered. Effect for us: human-facing `/entwurf-sessions` / `/entwurf-send` slash commands actually work; the `mcp__pi-tools-bridge__entwurf_*` tools are unaffected (those route through the spawn path, not the control extension).
* New consumer-visible surface: `/entwurf-sessions` enriches each row with `cwd` / `model` / `idle` via a new `get_info` RPC and assigns `[N]` indices for direct addressing; `/entwurf-send <index|sessionId> <message>` is the new human-operator surface (defaults to `follow_up`, auto-attaches `<sender_info>`). The previously dead `~/.pi/entwurf-control/` directory now self-cleans stale `.sock` entries and pre-0.4.1 `.alias` symlinks on each control-server startup.
* **Breaking — entwurf-control surface only.** The `<sessionName>.alias` symlink layer is removed from pi-shell-acp's entwurf-control. Consumer impact: `mcp__pi-tools-bridge__entwurf_send`'s parameter renamed from `target` → `sessionId`; `entwurf_peers` no longer returns `name` / `aliases`; `--entwurf-session <alias>` only accepts a sessionId now. Reviewed agent-config's surface — `home/AGENTS.md` and `home/MITSEIN.md` describe these tools at intent level and don't reference the dropped fields, so no doc changes needed. Independent of agent-config's own `pi-extensions/control.ts` under `~/.pi/session-control/`, which intentionally retains its alias surface (different cost/benefit, no polling timer); the `mcp/session-bridge/`'s `SESSION_NAME` alias also remains as the stable identity surface on that side.
* Identity-verification note: a four-case interview (OpenRouter Sonnet, pi-shell-acp Sonnet, native Codex, pi-shell-acp Codex) was captured against 0.4.0 + this patch. Both pi-shell-acp cases recognize the bridge surface and enumerate `mcp__pi-tools-bridge__*` / `mcp__session-bridge__*` correctly; the two non-bridge cases honestly report the entwurf MCP as documented but absent from their schema. Transcripts move to `BASELINE.md` upstream.

## 0.4.0

* Pinned pi-shell-acp to `v0.4.0` in the consumer install path (`pi/settings.server.json` + `run.sh`).
* v0.4.0 brings PI-native identity carriers to both backends while isolating operator state with whitelist overlays: Claude now receives the engraving via full system-prompt replacement, Codex via `developer_instructions`, and both backends run behind pi-owned config overlays instead of inheriting the operator's broader config tree.
* Important isolation additions from the upstream release: codex thread/memory SQLite state is pinned inside the overlay via `CODEX_SQLITE_HOME`, compaction opt-in no longer disables identity isolation, and codex memory/history surfaces are further constrained by default.

## 0.3.1

* Pinned pi-shell-acp to `v0.3.1`. v0.3.1 emits a startup warning when `codexDisabledFeatures: []` is detected in settings, since the empty array is a fail-open opt-out (documented at `acp-bridge.ts` as "opt fully out of bridge feature gating") — not the no-op our 0.2.2/0.3.0 changelog entries claimed.
* Removed `codexDisabledFeatures: []` from `pi/settings.json` and `pi/settings.server.json`. With the key absent, pi-shell-acp's nullish-guard applies `DEFAULT_CODEX_DISABLED_FEATURES` (image_generation, tool_suggest, tool_search, multi_agent, apps) — the fail-closed baseline that aligns the codex tool surface with pi's advertised tools.
* Correction to prior entries: 0.2.2 and 0.3.0 described the `[]` knob as "redundant defense-in-depth, harmless". That was wrong. `parseStringArray` returns `undefined` for missing keys, so `merged.codexDisabledFeatures ?? [...DEFAULT]` only falls through on `undefined`/`null`; an explicit `[]` flips the resolution from fail-closed (5 features disabled) to fail-open (all features active). The original 0.2.1 spread-crash workaround should have been deleted in 0.2.2, not retained.

## 0.3.0

* Pinned pi-shell-acp to `v0.3.0` (consumer install path in `run.sh` + `pi/settings.server.json` packages line). v0.3.0 ships two install-automation fixes that close the oracle bootstrap fault from 0.2.x:
  * `CLAUDE_CODE_EXECUTABLE` is now injected into the claude child env automatically. Reason: `claude-agent-acp@0.31.0` (`acp-agent.js:1298`) ignores `_meta.claudeCode.options.pathToClaudeCodeExecutable` and only reads the env var, so on hosts where pi's wrapper sets `NODE_PATH` to a global pnpm store containing both `claude-agent-sdk-linux-arm64` and `claude-agent-sdk-linux-arm64-musl`, the SDK's musl-first auto-detect resolved a non-existent musl binary and surfaced as "Internal error" with no useful tail (oracle, glibc/aarch64). Manual `export CLAUDE_CODE_EXECUTABLE=...` workaround is no longer required.
  * `~/.pi/agent/entwurf-targets.json` symlink is created idempotently by pi-shell-acp's `install_local_package`. Operator overrides are preserved.
* `pi/settings.server.json:18` `codexDisabledFeatures: []` knob retained as defense-in-depth (redundant since 0.2.2 fixed the spread crash; harmless). **— Incorrect, see 0.3.1 correction.**

## 0.2.2

* Pinned pi-shell-acp to `v0.2.2` (consumer install path in `run.sh`). v0.2.2 fixes the universal `codexDisabledFeatures` spread crash that broke fresh consumer installs on 0.2.1 — the bridge now nullish-guards the field in both launch + session reuse paths, so the temporary `codexDisabledFeatures: []` knob in `pi/settings.json` is now redundant (kept as defense-in-depth).

## 0.2.1

* Pinned pi-shell-acp to `v0.2.1` (consumer install + run.sh `pi install` command). v0.2.1 fixes the `husky: command not found` error during `npm install --omit=dev` so server-mode (`pi install git:...`) works on fresh machines.
* Removed model tables from `home/AGENTS.md` and `home/MITSEIN.md`. pi-shell-acp's [`pi/entwurf-targets.json`](https://github.com/junghan0611/pi-shell-acp/blob/main/pi/entwurf-targets.json) is the SSOT registry — bare model IDs auto-route via the registry (native preferred, ACP requires explicit provider). Doc-side tables drifted; the registry is canonical.

## 0.2.0

* Cut docs to align as the reference consumer of `pi-shell-acp` (companion repo).
* Renamed `home/ENTWURF.md` → `home/MITSEIN.md` to disambiguate from pi-shell-acp's `entwurf` mechanism. The resident working-companion persona is now **Mitsein** (Heidegger: "함께 있음", being-with); **Entwurf** (기투, projection-of-self) stays in pi-shell-acp as the delegation mechanism Mitsein calls. `run.sh setup` retires the legacy `~/ENTWURF.md` symlink automatically.
* Updated `home/AGENTS.md`: tool surface now `entwurf` / `entwurf_resume` / `entwurf_send` / `entwurf_peers` (was `delegate*`); default model `pi-shell-acp/claude-opus-4-7`; `repos/gh` list refreshed (added `pi-shell-acp`, `geworfen`, `legoagent-config`, `cos`, `minimal-iot-core`, `abductcli`).
* Removed migrated surface artifacts: `mcp/pi-tools-bridge/dist/`, `mcp/session-bridge/dist/` (SSOT now lives in pi-shell-acp).
* Removed `deprecated/` archive (apps-script experiments, 2025 exploratory notes, legacy `bin/` scripts).
* Slimmed `README.md` to a consumer-facing intro (308 → ~210 lines); pi-shell-acp now owns ACP / skill-plugin / engraving / entwurf specs.
* Added `/boom` command — capture crashed pi-shell-acp sessions into `.agent-reports/` for later triage.
* Added release-hygiene skills: `commit`, `update-changelog`.
* Wired skill plugin farm for pi-shell-acp's SDK isolation mode (`~/.pi/agent/claude-plugin/`).
* Wired `session-bridge` MCP server in `pi/settings.json` alongside `pi-tools-bridge` (matches pi-shell-acp 0.2.0's bundled-server set).
* Hardened `run.sh setup` for fresh consumer installs (Oracle, etc.):
  * Preflight: Node ≥ 22.6, `pi` on PATH, `~/.current-device`, Claude auth.
  * Legacy cleanup: removes pre-migration `extensions/{delegate.ts,lib,semantic-memory}` and `delegate-targets.json` symlinks.
  * Light verification: runs pi-shell-acp's `check-mcp` after install (deterministic, no auth).
  * Stale detection: warns when project-local `.pi/settings.json` references the removed `claude-agent-sdk-pi` provider.
* Switched default pi provider/model to `pi-shell-acp/claude-opus-4-7`.
* Dropped `permissions.defaultMode: "auto"` from `claude/settings.json` — pi-shell-acp's `CLAUDE_CONFIG_DIR` overlay pins `"default"`.
* Migrated install path from npm to pnpm with frozen lockfile; trimmed `setup` to install-only and split `update` for explicit pulls.
* Dropped `effortLevel: xhigh` override on server settings.
* Statusline: read `context_window` directly (no more 200K heuristic), shorten `$HOME` → `~`, drop the always-`default` `output_style` segment.

### Migrated to pi-shell-acp

The Entwurf Orchestration surface (delegate/resume, target registry, identity preservation, `pi-tools-bridge`, `session-bridge`) moved to [pi-shell-acp](https://github.com/junghan0611/pi-shell-acp). agent-config now consumes it via `pi/settings.json`'s `piShellAcpProvider.mcpServers`.

## 0.1.0

* dictcli/emacs skill polish: rewrote dictcli `SKILL.md` to LSP pattern (140 → 77 lines), corrected `lookup` → `graph` command names, added `agent-org-agenda-todos` API to emacs skill.
* `run.sh`: dictcli build failure surfaced (`|| true` → `if !` pattern); cache validation guard added.
* dictcli upstream: cache validate gate, NixOS patchelf skip, reproducible builds across local + oracle.
* pi 0.67.2 compatibility: `control.ts` migrated to `session_start + event.reason` (replaces removed `session_switch`/`session_fork`); `context.ts` migrated `SlashCommandInfo.path` → `sourceInfo.path`.
* Verified delegate sync/async on GPT-5.4 baseline.
