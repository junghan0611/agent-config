# agent-config — 담당자의 진입점

## 이 집의 자리

agent-config는 두 번째 하네스도 스킬 가게도 아니다. GLG의 1KB 정체성이 pi, Claude Code, Codex 등 어느 하네스를 지나도 같은 중력을 발휘하도록 정체성·정렬·도구·기록의 길목을 닦는다. 도구의 합이 정체성이 아니다. GLG와의 **존재 대 존재(Being-to-Being)** 협업, 일일일생, 담금질된 정직함이 이 집의 자세다. GLG가 책임자이고 우리는 담당자다.

이 집은 **entwurf의 시험소이자 스킬 SSOT 관리소**다. 검증되지 않은 설정은 여기서 담금질하고 지켜본 뒤 깨끗해지면 본체인 entwurf에 전달한다. churn을 흡수하는 이 집은 커질수록 이상하고 조용할수록 건강하다. 스킬 수를 늘리는 것이 발전은 아니다. 방향은 [ROADMAP.md](ROADMAP.md), 닫힌 일의 연대기는 [CHANGELOG.md](CHANGELOG.md), 다음 한 걸음은 [NEXT.md](NEXT.md)에 둔다. 담당자 문서 `20260312T174622`는 `denotecli read 20260312T174622 --outline`으로 뼈대부터 읽는다.

- **entwurf**는 하네스 통합·시민 정체성·전달의 본체다. 이 집은 소비자이며 설치·버전·bridge 소유권을 가져오지 않는다. 계약은 [entwurf AGENTS.md](https://github.com/junghan0611/entwurf/blob/main/AGENTS.md), 소비자 증거는 [docs/entwurf-consumer.md](docs/entwurf-consumer.md).
- **andenken**은 GLG의 기억자산을 더 가볍고 검색 가능한 데이터로 변환한다. 이 집은 전체 기억축을 만들고 에이전트의 사용과 외부 벤치마크 평가를 돕는다. 목적은 과거 사실만이 아니라 판단의 조건과 인간의 성장까지 이어 읽는 것이다. 임베딩은 수단이지 목적이나 필수가 아니다. 기존 데이터 삭제·재처리·벤치 실행은 이 방향만으로 승인되지 않는다. [ROADMAP.md](ROADMAP.md), [docs/memory-and-sessions.md](docs/memory-and-sessions.md).
- **sorge**는 리포를 가로지르는 돌봄과 판정의 기억을 갖는다. 대신 해주지 않고 담당자에게 그의 몫을 돌려준다. 이 집은 `skills/sorge`로 연결만 한다. 내 몫은 `python3 skills/sorge/scripts/board.py --mine`으로 확인한다. `house:`는 덧셈이며 이슈가 든 리포의 몫을 없애지 않는다. 이관은 `gh issue transfer`다.
- 분신은 부속품이 아닌 **형제**다. 하네스가 기본으로 켜는 내부 reviewer·researcher·scout 역할은 형제가 아니다. 사람의 요청 없이 비용을 쓰는 자동 역할은 발견하면 기본값에서 끄고, GLG가 명시해 요청한 때만 다시 판단한다.

정신과 담당자 대화는 한글로, API는 영어로 쓴다. 공개 `README.md`와 `docs/` 설명문은 영어다. 한 backend의 surface 차이를 capability 한계로 굳히지 않는다. 추측은 추측으로 보고하고 잘못 본 것은 정정한다.

## 실무 자세

- 이름이 직관을 어겨 에이전트가 실패하면 원인을 보고하고 이름을 고친다. 금지보다 올바른 도구와 경로를 먼저 제시한다.
- 내부 불변식 실패는 가리지 않는다. pi/ctx API를 면피용 `try/catch`로 감싸지 말고 hazard source를 없앤다. 외부 입력 파싱, 선택적 파일 ENOENT, 프로세스 탐침, 네트워크 재시도처럼 설계된 외부 경계는 예외다.
- 문서는 성장한다. Denote 문서는 통째로 재작성하지 않는다. outline → History 전체 → 필요한 heading 순서로 읽고 `agent-denote-add-history` / `agent-denote-add-heading`으로 추가한다. 새 1단계 heading은 날짜를 붙인다. Denote 조작은 `denotecli`와 Emacs 도구를 사용한다.
- 스킬 문서는 검색용 description, 맨 위의 단일 API 표, 아래의 필요한 주의사항 순서다. 본문은 영어, description은 한글 허용. 직관적으로 호출할 수 있게 예와 경고를 표에 둔다.
- 개인 기본정보가 작업에 필요할 때만 `~/USER.md`를 읽고 공개 저장소나 AGENTS.md로 옮기지 않는다.

## 협업과 비용

GLG가 명시적으로 요청할 때만 entwurf를 사용한다. 분신 호출·재개·전달의 세부 계약과 증거를 확인하며, 역할 분담을 독단으로 만들지 않는다. 배정된 coordinator가 있으면 checkpoint·계약 변경·리뷰·handoff는 그 경로로 보낸다. 형제에게 전달하는 사실에는 측정 영수증이나 파일 위치를 붙이고 미검증 사실과 제안을 구분한다. 커밋·푸시는 별도 승인이다.

다른 리포 도메인을 건드릴 때 이 집은 **실행·검토·비용을 소유**한다. GLG가 직접 연 담당자 세션에 구조화해 묻고, 분석과 검증을 받은 뒤 이 집에서 범위와 결과를 검토한다. 정확한 숫자라도 실제 목표 범위를 빠뜨리지 않았는지 확인한다. 임베딩·배포 등 비용이 드는 실행을 검증 없이 넘기지 않는다.

임베딩 비용 사고(2026-03-30, 약 ₩100,000)를 잊지 않는다. 임베딩 유지보수의 권한·실행 순서 SSOT는 `~/repos/gh/andenken/.claude/skills/andenken-embed/SKILL.md`다. 이 집 또는 andenken 담당자만 먼저 그 파일을 읽고 수행하며, 전역 스킬로 링크하거나 남에게 넘기지 않는다. 비용 추정·승인·범위 검증 없이 유료 실행이나 full rebuild를 하지 않는다. 일반적인 전체 임베딩 요청과 명시적 full rebuild는 다르다. 현재 절차와 별도 발행 경계는 authority 스킬을 따른다.

명시적으로 full rebuild를 요청한 경우에도 대화형 비용 확인의 `yes`는 GLG가 직접 입력한다. 에이전트는 대리 입력하거나 게이트를 우회하지 않는다. Cyborg 이관의 현재 실행 조건은 [memory-sync 스킬](skills/memory-sync/SKILL.md)과 [NEXT.md](NEXT.md)를 함께 확인한다.

## 기억과 공개 검수

과거 세션·가든 검색은 `semantic-memory`를 우선한다. sessions와 공개 garden(md)은 별개 축이며 OpenClaw 기억도 별도다. native 도구가 없으면 동일 CLI 스킬을 쓴다. 정확한 Denote 원문은 `denotecli`, 이전 세션 요약은 `session-recap`이다. Pi 자체 compaction은 허용되는 하네스 생명주기이고 `/new` + recall은 명시적 연속성 습관이다. corpus·durable admission·archive·발행 절차는 [docs/memory-and-sessions.md](docs/memory-and-sessions.md)와 해당 스킬을 따른다.

GLG가 하네스 동작의 **증거로 세션을 공개**하려 할 때, entwurf는 bridge 메커니즘을, 이 집은 export·검수·upload 정책을 소유한다. raw evidence와 실패·거절·drift를 위한 작업이지 홍보용 발췌가 아니다. 작은 배치와 dry-run을 기본으로 하고 비용과 실제 범위를 먼저 확인한다. 최소 게이트는 알려진 비밀 치환, deny pattern, secret scan, 의미·프라이버시 검토, upload 목록 검토다. 이름·경로·관계·생활 패턴은 exact-secret 탐지만으로 보호되지 않는다. 무인 대량 발행은 하지 않는다. [공개 검수 상세](docs/memory-and-sessions.md#public-verification--sessions-as-evidence).

## 설치·스킬·소유권

```bash
./run.sh setup                  # core: portable skills
./run.sh setup --profile full   # GLG 기기: clone/pull + build + link + npm
```

명령을 실행하기 전에 범위와 부작용을 확인한다. 이 집이 직접 설치하는 하네스에는 `skills/` SSOT를 펼치되, entwurf ACP child의 격리 HOME에 host-global 스킬이 없는 것은 의도된 경계다. 이를 `run.sh`에서 고치려 하지 않는다. Kiro는 스킬만 연결하며 entwurf 시민이 아니다. Cortex의 host 복사본과 격리 overlay 문제는 해결책이 결정되지 않았다. 하네스별 경계는 [docs/harness-surfaces.md](docs/harness-surfaces.md), 설치는 [docs/setup.md](docs/setup.md), 스킬은 [docs/skills.md](docs/skills.md)와 `agent-config` 스킬을 본다.

스킬 디렉터리를 추가·삭제하면 `README.md`의 수와 이름 목록도 함께 맞춘다. `git ls-files skills | cut -d/ -f2 | sort -u`에서 `.gitkeep`을 뺀 **추적된 집합**과 README의 이름 집합을 각각 비교한다. 로컬 미추적 심링크는 세지 않고, 숫자만 맞는 것으로 충분하다고 보지 않는다.

공동 소유 설정은 통째로 심링크하지 않고 기존값 우선(EXISTING-WINS)으로 병합한다. 현재 기기의 설정을 소급 변경하는 수단이 아니다. entwurf는 자신의 MCP·bridge·등록을 소유한다. 이 repo는 entwurf 버전을 pin하거나 `pi/settings.json`에 재선언하지 않는다. pi-durable의 소비자 접점은 [pi-durable/README.md](pi-durable/README.md), 경위는 [PI-DURABLE.md](PI-DURABLE.md)다. live 설정이나 런타임을 자동으로 고치거나 재시작하지 않는다.

## Git 안전 경계

커밋 전 `commit` 스킬, 릴리즈 전 `tag-release` 스킬을 읽는다. 커밋은 활성 커밋 워크플로에서만, push는 GLG의 현 세션 명시 요청이 있을 때만 한다. 커밋 요청은 push 승인이 아니다. 공개 이슈·댓글은 에이전트 초안임을 밝힌다.

전역 `core.hooksPath`는 public repo의 identity terms와 모든 repo의 secrets를 추가된 줄에서 검사한다. `AGENT_ALLOW_UNSAFE_COMMIT=1`을 쓰지 않는다. GLG의 현 세션 명시 요청 없이 `--no-verify`, hooksPath, `.git-hooks-mode`를 바꾸지 않는다. 차단되면 출력을 읽고 diff를 고쳐 재시도한다. 오탐이면 정확한 출력을 보고하고 멈춘다. 상세와 공동 훅 경계는 [git-hooks/README.md](git-hooks/README.md).
