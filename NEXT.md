# NEXT — agent-config

## 2026-12-31 · glgdot → pi-durable 코디: 회상 검수 인계 (기존 RAIL과 별개)

GLG가 직접 다시 불러 검수할 예정. [Entwurf #170](https://github.com/junghan0611/entwurf/issues/170#issuecomment-8241172178)의 질문은 “같은 주소로 돌아온 뒤 요약에서 빠진 예외를 스스로 찾아 판단에 쓰는가?”다. Oracle 본 리포의 기본 `index.mjs`에 [`durable_recall`](pi-durable/RECALL-TRIAL.md)을 추가했다. 현재 실행 중인 세션에 자동 적용되지 않는다.

- 이 리포에서 기존 대화 선택: `pdr` (Oracle: `entwurf pi-durable --resume --native-module "$HOME/repos/gh/agent-config/pi-durable/index.mjs"`). 동일 세션의 두 번째 owner를 열지 않는다.
- 합성 SQLite 압축·재개 뒤 강제 조회와 별도 실제 PTY `--continue`에서 도구·결과 표시까지 확인. 운영 DB 직접 열기나 Andenken 색인 불필요. 과거 인용은 새 지시가 아니며 현재 모델에 재전송될 수 있다.
- Oracle 검수: 격리 PTY 재개에서 도구 1회 등록 및 합성 원문 표시, 이 운영 세션에서도 도구 노출을 확인했다. 기존 도구·작업 목록에 recall을 추가한 정확한 기대값으로 갱신한 뒤 전체 합성 회귀 78/78(#11517). 사용자 요청에 따라 Code Mode는 이번 범위에서 제외한다.
- 남은 검수: 독립 합성 세션에서 요약·현재 입력에 없는 예외를 두고, 검색을 시키지 않은 중립 요청으로 실제 모델의 자발적 호출 → 근거 ID → 판단·사용자 보고를 관찰. 예외만 뒤집은 쌍으로 대조. 이 인계를 읽은 코디가 직접 찾는 것만으로는 비유도 실험이 아니다. 우리 모듈에서 먼저 사용하고 유용성을 확인한 뒤 Entwurf 기본 제공을 논의한다. Entwurf가 같은 기능을 맡으면 여기서 중복 구현을 걷는다.

# RAIL — 현재 좌표

- [x] **1. 로컬 후보 검수** — Cyborg JSONL 회수, 세션·가든 조립 후보에서 실제 검색과 발췌 확인.
- [x] **2. durable v3 읽기 검수** — Andenken `f0e3af1` 푸시, 합성 검증만 완료.
- [ ] **3. 어제까지의 증분 계약** ← CURRENT: 12/28 회수 뒤 발견한 JSONL 자정 누락을 Andenken에서 재현·수선한 뒤 Cyborg 기본 경로 재검수.
- [ ] **4. Oracle DB-only 배포/hosted 검색** ← PAUSED: 명시 요청과 대상별 검증 전에는 실행하지 않는다.

# NOW — 코디를 멈추지 않는 공용 기억 갱신

- Current (12/30): Cyborg 기본 세션·가든은 12/7 세대다. 12/28 원본 회수 뒤 자정 이후 발화 때문에 이전 내용까지 빠진 JSONL 9개를 확인해 빌드를 중지했다(#7950/#7973). Andenken 정본은 durable v3 리더 `f0e3af1`; JSONL 자정 정책은 아직 바뀌지 않았다.
- 12/29 00:05 KST 일회성 관측 완료: 같은 장부·코드에서 90일 창을 하루 이동하자 상한 제외 9개가 모두 재선택됐다(이후 제외 0, JSONL 1,128개). 최신 적격 SEND는 Cyborg 12/28 23:09 · Oracle 12/7 09:38 · ThinkPad 11/16 10:08 KST. `~/.local/state/andenken/cutoff-timer-20261229.*/summary.json` 영수증. 날짜가 바뀌면 가려지는 결함이지 수선이 아니다. 12/30에도 원본 장부는 12/28 회수 때와 동일하며, Cyborg-only 회수 미리보기는 약 234MB 갱신 예정(실복사 없음)이다.
- 첫 검토: Andenken `candidate-plan.ts`의 파일 마지막 SEND 문턱과 `candidate-build.ts`의 동일 파일 핀을 **선택 단위와 시간 상한이 명시된 새 정책 세대**로 검토한다. 장수 Pi·Claude JSONL 합성 회귀에서 자정 전 발화 보존·이후 제외·기존 ID와 S0 유지, plan/build/resume 일치를 먼저 증명한다. 과거 하한 바깥 문맥의 보존 정책을 묵시적으로 바꾸지 않는다. 그 뒤 Cyborg 회수→새 핀/후보→기본 검수로 이어간다. 미래 자정으로 덮거나 중지 후보를 재개하지 않는다.
- Next: [Andenken `f0e3af1`](https://github.com/junghan0611/andenken/commit/f0e3af1eb2b98040deaa8752619980ca3b8e2a51)과 Andenken `NEXT.md`에서 재개한다. Entwurf가 실행 중인 코디의 **완료된 발화만** 안전하게 내보내는 지원 표면을 확인하고, Andenken이 이전 워터마크 이후만 중복 없이 편입하는 계약을 맞춘다. 첫 실제 v3 입력은 명시 승인 후 API-0 읽기·출처·보류·재실행 검증 → 새 소스 핀으로 계획 → 평소 `search-sessions`에서 찾기 순서. 라이브 DB를 직접 열거나 저장 스키마를 우회하는 방식을 대체책으로 쓰지 않는다.
- 검수 기준: 오늘 갱신 시 **어제 KST 종료까지 완료된 대화**를 코디별로 어디까지 찾는지 증명한다. 오늘 몇 시간치 지연은 허용한다. 보류·출처 불명과 마지막 안전 워터마크를 따로 보고한다. 코디는 종료·재시작하지 않는다. 공용 DB는 선택한 텍스트 청크·벡터·출처와 대응 매니페스트만, SQLite 원본은 분리한다.
- 운영 완료 기준(12/28 GLG): 승인된 원본 회수 → 시간·기기별 커버리지 계획 → 양축 후보 검증 → Cyborg 기본 전환 → 기본 경로에서 기대한 최근 발화와 가든 검색 확인. 후보 생성만으로 최신이라고 하지 않는다. 실패/보류 시 기존 기본 세대와 이유를 먼저 보고한다. 읽기·쓰기 정지와 검증된 복구본 없이 [설치](skills/memory-sync/SKILL.md#deploy--one-layout-on-every-machine-glg-2026-12-07)하지 않는다. 전환 성공 후 이전 **DB 세트만** 제거하며 원본은 보존한다. 원격은 별도 승인 시 DB 세트만, hosted 전환은 계속 보류한다.

# RECENT

- 12/28 #8042: 지난 검증 세트를 재사용해 로컬 가든 49개 파일·500개 청크 갱신. 순수 가든 후보 15,420개, 중복·원본 누락 0, 1024d 표본과 검색 5건 통과. `~/.local/state/andenken/garden-20261228.*/data`와 #8042의 영수증을 대조한다. 가든만 기본 경로에 따로 얹지는 않았다.
- 12/22 #7347: Cyborg만 적격 JSONL을 회수(약 696MB 갱신); 아카이브 원본·장부는 worktree가 `484df704`보다 앞섰고 체크포인트·push는 하지 않았다. KST `[09-23, 12-22)`의 최신 적격 SEND는 12/21 18:34였다.
- #7376/#7494: 세션 57,502개(JSONL 57,396 + 기존 durable 106), 가든 15,407개, 로컬 BGE-M3/1024d. 중복·원본 누락 0, 두 축 실제 검색 및 최근 세션 발췌 통과. Cyborg의 `~/.local/state/andenken/refresh-20261222.*/assembled`에서 해당 영수증과 해시를 대조해 정확한 후보(약 438MiB)를 확인한다. 기본 DB와 Oracle 미변경.
- #7221/#7289: 가든 추정의 기본 분할과 실제 쓰기 분할이 달라 1,492개로 과대 집계됐다. 실제 쓰기 기준으로 기존 해시와 일치한 1,415개를 제외했으며, 격리 갱신 검수는 통과했다. 추정기 정합 수정은 별도다.

## 보류 — 대화 입력 UX

- Next: [`draw`](skills/draw/SKILL.md)로 창 열기 → 사각형·화살표 → `Save PNG` → 안내받은 경로를 Pi·pi-durable·Claude Code에서 수동 전달할 수 있는지 무해한 이미지로 확인한다. 자동 주입은 하지 않는다.
- [entwurf#156](https://github.com/junghan0611/entwurf/issues/156): durable에 이미 제출한 프롬프트 **원문 복사**와 붙여넣기 계약을 소비자 측에서 추적한다. `Ctrl+G` **현재 초안 편집**은 별도 동작이다. durable 공개 확장 표면에 editor/terminal 왕복 hook이 노출되면 이 집이 Emacs 연동 정책을 품고, 아니면 Entwurf reference shell에서 action 연결을 검토한다. 화면 스크래핑·라이브 SQLite로 대체하지 않는다.

## 공용 M365 — 남은 검수

- Current (12/31): Cyborg의 Pi·Entwurf Claude·Claude Code·Codex가 같은 [`m365`](skills/m365/SKILL.md)를 쓴다. 기존 Microsoft 커넥터는 계정 연결 해제와 사용자 설정 비활성화를 함께 적용했다. 재개한 Claude Code 세션과 Codex 세션에서 기존 도구가 보이지 않았다. 둘 중 어느 쪽의 효과인지는 분리하지 못했다. Oracle 사용자 설정은 바꾸지 않았다.
- **새 세션 검수:** [네이티브 검수 절차](docs/microsoft-365.md#native-skill-discovery-before-connector-cutover)대로 새 Claude Code·Codex 세션에서 공용 스킬, 커넥터 부재, Microsoft와 무관한 커넥터의 양성 대조를 확인한다. 재개 때 함께 사라진 무관한 도구 4개(클라우드 세션 조회 1, MCP 리소스 3)의 원인도 본다.
- **쓰기 실사용:** 점검한 권한이 Cyborg 토큰에 있고 To Do 쓰기는 GLG가 확인했다. 초안, 발송, 삭제, 공유 사서함, 일정, Teams, 파일, Excel, Planner는 요청이 있을 때 실행하고 결과를 확인한다. 토큰 권한은 대상 리소스 접근을 증명하지 않는다. 승인 상세는 내부 기록에 둔다.
- **읽기 실사용:** Cyborg 일반 Pi와 pi-durable의 업무 읽기, 필요한 [Oracle](docs/microsoft-365.md#oracle-over-ssh) 교차 조회가 남았다. 지금까지 pi-durable은 Oracle에서 계정·Inbox ID 조회, 일반 Pi는 Oracle에서 Teams 채팅 한 곳의 하루 읽기까지 확인했다. Flow는 별도 권한과 환경 역할을 먼저 확인한다.

## 보류 — Entwurf 0.80.0 출하 후 토큰 노출 재발 방지

- GLG가 반복 노출을 보고했다. 전달받은 실패 방식: tmux 환경을 `grep '^PI_'`로 걸러도 값까지 출력된다. 이쪽에서 값·로그를 다시 열어 확인하지 않는다.
- 출하 후 두 소유권으로 수선: **Entwurf**는 릴리즈 사전 검사에서 필요한 변수명만 허용하고 값 대신 설정됨/없음만 보고한다(환경 전체 덤프 금지). **agent-config**는 봇 토큰을 tmux 전역에서 빼고 발송 프로세스에만 주입할 수 있는지 검토한다. 합성 토큰으로 stdout/stderr에 값이 남지 않는지 회귀 검증한다.
- 노출된 토큰의 교체는 별도 후속으로 추적한다. 이 인계로 비밀 조회·교체, 라이브 설정 변경, 형제 발신, 출하 변경을 실행하지 않는다.

## 보류 — Oracle 검색

- Current: Cyborg 기본 검색과 Oracle 격리 DB-only 최근 조회는 확인됐다. Oracle은 교체된 키로 같은 공개 문장의 직접 API 호출 1회에 성공했으나, 이전 요청과 응답 모델 ID가 달라 제공자 고정·호환성·실제 검색은 미검증이다.
- Next: 요청이 오면 [memory-sync](skills/memory-sync/SKILL.md)와 Andenken `probes/hosted-query/README.md`에서 재개. 실제 제공자 확인과 동일 조건 비교, 사람 attestation, 승인된 공개 질의의 정식 CLI 검수 순서. 추가 호출, 전환, 원문 복제·OpenClaw·유료 재임베딩은 지금 하지 않는다.

## 이력 — Cyborg 정본 이관 (2026-11-25, 현행 지시 아님)

1. **데이터 배치 완료:** 업무/COS, `repos/gh`(`memex-kb` 포함), `sync`/Org 체크섬 확인. `~/nixos-config` 링크·Home Manager tmux 확인. Syncthing 등록은 GLG 몫. 프로젝트별 비밀 설정과 USB에만 있는 자료는 아직 미대조.
2. **개발 환경 마감:** Pi·Claude·Codex 설치, Entwurf **소비자판** 0.62.0/core PASS. 새 Cyborg 세션만 시작. 로그인 및 Codex 최초 훅 승인 GLG 몫. full의 `lifetract` 자정 의존 2건 및 UTC 날짜 기대값 2건을 Cyborg의 `~/repos/gh/lifetract/lifetract/` 작업 트리에서 수정, `CGO_ENABLED=0 go test -count=1 ./...` KST·UTC·LA 통과. lifetract `75fad0e`를 개인 SSH `git@github.com`으로 main에 push 및 agenda 도장 완료, Cyborg `./run.sh setup --profile full` PASS (작업 #126, exit 0, 바이너리 6/6, lifetract static 정상); `browser-tools` 의존성 설치 및 합성 5건 통과(실브라우저 미검증), `gog` PATH 확인, 인증 미검증. 시스템 switch 미실행.
3. **CURRENT — 아카이브 정본과 실행 기기를 Cyborg에서 확정:** 코퍼스는 `~/repos/gh/session` (0700, 현재 env 일치). Terra `20261125T043747-ed84a4` 검수와 독립 `sha256sum -c` #243 일치: 3,942건 중 본문 일치 3,783, annex 포인터만 159(Oracle 125, ThinkPad 34), 경로 누락 0. Pi Terra `20261125T044951-cedb55`의 Oracle SSH 읽기 실측: 159/159 모두 같은 corpus 경로와 annex object 양쪽에서 일반파일·기대 크기 일치, Oracle 원본 SHA 159/159 일치, Cyborg 별도 staging `~/repos/gh/session-recovery-159-ri9nzjcp`에 159/159 도착 SHA·크기 재검증(bg02 exit 0), 운영 코퍼스에 미병합. 11/16 독립 후보 `~/repos/gh/session-candidate-3942-i3d5ouxs` 전수 SHA/크기 통과(3942/3942, 누락·추가·오류 0, bg03). 장부 이후 75건은 메타데이터만 `~/repos/gh/session-candidate-inventory-rbuz3awr/`, 상태 미확인으로 제외. Andenken #185 API-0: MD 증분 ~616청크/647k 토큰/$0.0065; sessions 격리 경로가 manifest 절대키와 달라 증분 미산정, durable winner-path 거절, legacy 전체 비교치 ~$0.49는 운영 견적 아님. 개시 차단: authority 기본 thinkpad, 기존 세션/durable 경로·정책 정합, OpenClaw watermark 부재; 시간 미산정. 본문 회수와 집계 이후 세션 대조는 별개. nixos-config `4ecec0` #392: RTX4060 8B/4096d·4B/2560d 둘 다 GPU smoke 통과, 반복 단문만 검증(배치·검색 호환 미검증). ThinkPad는 옛 세션 보관처, 회수의 주축은 Cyborg·Oracle, laptop은 상시 운영 전제에서 제외. 기존 OpenRouter 인덱스는 복구용으로만 보존; 현행 선택은 아래 로컬 BGE-M3. 추가분 편입·인덱싱 미실행. 원래 기기별 경로 유지, Cyborg를 실행 기기로 지정하되 옛 기기 레이블은 바꾸지 않는다.
4. **다음 한 수:** Andenken authority 스킬로 Cyborg에서 기기 판별·gather 입력/대상·annex 원격/객체 소유권·비용 추정을 API-0으로 확인한다. Git/annex는 기존 이력·객체를 재연결할 수 있는지 먼저 검증하고, 곧장 재초기화하거나 옛 매니페스트를 덮어쓰지 않는다. 회수되지 않은 포인터는 별도 누락으로 기록하고 승인된 범위만 사용한다. 검증이 끝나면 Cyborg를 단일 작업 정본으로 지정하고, 기존 사본은 보존용으로만 구분한다. 사본 삭제는 별도 판단. 활성 세션 복원/재개 없음, 유료 임베딩·Oracle 게시 별도 승인.

- **CURRENT 모델 결정:** GLG는 새 로컬 인덱스에 Cyborg Ollama BGE-M3, Oracle OpenClaw의 새 임베딩에 OpenRouter `baai/bge-m3`를 선택. nixos-config #750: RTX 100% GPU, 1024d, warm 0.163–0.175s, VRAM 761 MiB 실측(전체 작업 ETA 아님). Ollama 질의와 OpenRouter 문서 사이 검색 적합성은 별도 격리 시험(차원 일치만으로 호환 판정 금지). 현행 4096d DB/manifest·원본을 보존하고 새 1024d 세대에 기존 벡터를 섞지 않는다. sessions 첫 범위는 최근 90일 유지. Cyborg 격리 합성 MD E2E 통과(1024d/2행/교차언어 top1 2/2); 임시 서비스 종료. Andenken `d806671` 인계 및 독립 오프라인 #1475 통과(profile/candidate/OpenClaw). 현행 Qwen 호환 제거, 기존 세대는 이전 코드·설정과 함께 복구 전용. `memory-sync`·`semantic-memory` 수선. 다음: 이 HEAD로 90일 후보 plan 재산정 및 Oracle `memory_index_state.revision` 등 실수확 선행 조건 확인. `00c17c1`의 63,092청크는 과거 측정이며 빌드 미실행. Oracle OpenClaw 담당 `20261008T152203-145c2f`: OpenRouter BGE-M3 벡터 생성만, `memory_search` 차단 유지, 원문·cron 보존. Oracle producer 완료 후 Pi Terra 독립 읽기 전용 실측: 6봇 BGE-M3 1024d, 청크·벡터 각 10,619, 검사한 chunks/cache에 Qwen 그룹 0, 설정 `tools.deny`에 `memory_search` 존재. 원문 전수 보존·런타임 차단·실수확은 별도 미검증. 세션·가든 재색인, OpenClaw 수확·통합 색인·검색은 Cyborg 몫. 운영 전환·게시 미실행.

- **후보 구축 완료 → 운영 전환 대기:** 세 축의 구축·검수 성과는 `CHANGELOG.md` `v2026.11.26`. 다음은 검증된 세션+가든 공통 경로를 process-only 환경과 고정 Pi 빌드로 로드한 뒤 실제 Pi 도구와 가역적 전환 검수. OpenClaw 의미 검색은 교차 품질 재검수·호환 승인 전 보류. Cyborg session 원본과 검증 복사본은 Git 저장소가 아니므로 기존 비공개 git-annex 원격·장부·객체를 재연결하고 복구 검증 필요. 운영 전환·옛 DB 삭제·데이터 게시 없음.

- **BGE-M3 인계 순서 (GLG):** Andenken은 구현·교차검수에 집중하고, 검수 완료 후 커밋·푸시와 GLG DM. 이후 agent-config가 동일 커밋 diff로 사용자 경로를 검수하고 소비자 스킬을 수선한다. Qwen 실행 분기·fallback·4096d 기본값을 현행에 남기지 말고 이력은 CHANGELOG, 이전 인덱스는 복구용으로 분리. 사용자 검수와 스킬 수선이 끝난 뒤 전체 임베딩 단계로 넘어간다. 최근 90일 sessions / Garden / Oracle OpenClaw 수확 범위와 실행 게이트는 결과 인수 때 재확인.

- **이전 8B 준비 영수증(채택 취소, 시간 비교용):** 기존 운영 DB·manifest·policy 및 원본 보존, 별도 후보 세대만 준비. nixos-config #627: 합성 15분 5,316청크/실패 0, `/v1/embeddings` 4096d·batch 4·ctx 2048 확인, 임시 런타임 20분 상한. 기존 full wrapper는 OpenRouter 고정·control-v1 in-place 거절: 우회하지 않는다. 검증 기준본 최근 90일(세션 마지막 send KST 2026-08-27 이후, #264 61,149청크)의 약 2시간 53분은 8B 합성 처리량 단순 환산이며 BGE-M3 ETA 아님. 과거분 backfill 별도 결정.

- **`pass` 복구 완료:** 절차는 `nixos-config/docs/new-pc-migration.md`에 인계했다.

---

# 이전 작업 좌표 — OpenClaw·검색 품질 (현행 지시 아님)

- [ ] **1. OpenClaw 생산 지연의 실효 정책 확인** ← 별도 레인: 확대검수 원문 `EXPANDED-RESULT.md` 인수·DM1181 완료. 11/17 10:04/10:35 readonly 관측에서 bbot/mini 새파일이 색인에 없고 revision 변화0; 원인·실제 eligibility/mount 일치는U. GLG 요청으로 Oracle6f가 nixos-config 측 정책/trigger/hotfix를 검토하도록 ddb597 요청(운영 수선 승인 아님).
- [x] **2. 최소 API-0 관측** — 정상readonly집계2회·기존자료대조완료. SQLite read-mark부작용가능성명시. copy실험의원본hash불변은관측했으나kernel격리계약은미달이다. 최적화/토크나이저결과를적격production근거나보장으로승격하지않는다.
- [x] **3. 실제 질문의 검색 유용성** — 초기10개+확대22개query로FTS/vector/hybrid/strict·related분리. 4agent회수관측,조사형·긴꼬리miss남음. 확대817provider보고tokens/재시도0,실청구미확인. 일반적합격판정아님·운영reindex0.

- [ ] **4. 에이전트 세션 검색의 개선 효과 검수** ← CURRENT: 변경이 발동할 수 있는 독립 평가부터 선정.

## 닫힌 11/16 운영 좌표 — 재실행 대상 아님

- [x] **1. 과거 세션 B 후보 구축·기본 검수** — 구축 당시 범위와 비용·제외 경계는 CHANGELOG `v2026.11.16` 참조. 릴리즈 뒤 실제 채택은 아래3/4에서 완료했다.
- [x] **2. 교체 도구 구현·격리 검증·독립 리뷰** — 최종 generation `30a1741b…c67192`, 격리300/0·경계24/24. 코드 검토 마감이지 production 실행 인증은 아니다.
- [x] **3. 노트북 실사용 채택** — 16:50 실제 check/apply/native verify/inspect 전부0, unique133711/dim4096/dup0/orphan0·adopted-verified. 코디가 실행 원문을 읽어 인수(`G5-ACCEPTED.md`); 옛 DB·메타 보존, warm held.
- [x] **4. Oracle 실제 채택** — 17:35 check/apply/nativeverify/inspect 전부0·133711/4096/dup0/orphan0·adopted-verified, 양쪽4메타sha동일. 원문 직접 인수(`G9-ACCEPTED.md`); 옛 Oracle DB·원메타 보존, 강제종료·재시작0.
- [x] **5. OpenClaw 반영·Oracle 게시** — 17:51 import(seen10171/imported10164, API0, runId `20261116T084211Z-1429275-3116e6`), 17:53 `sync:openclaw:oracle --require-fts` rc0: 양쪽 11312 unique/4096/FTS healthy(indexed1047·unindexed10265·native query ok). 사전 보존: laptop `retained/20261116-openclaw-before`, Oracle 같은 경로 listsha `03757349…`/135파일. 영수증 `evidence-sonnet/oc-{pre,import,publish}.log`, `oc-publish-pre.txt`.
- [x] **6. G8 정상운영 복귀** — 17:55:02 holder(PID1279987/startTicks94552650/lock dev59 ino258/pane %85) fresh 확인 → 17:55:12 SIGTERM 1회 rc0, pid 소멸, lock 파일 보존·`flock -n` probe rc0. 9a515e 독립 재관측. 영수증 `evidence-sonnet/g8-release.log` (sha `a24d6706…8362c`). 해제 시점 post-adoption 쓰기 0(live ino12345954, 메타4 불변).

## 보류 — 검색 품질과 이전 확대 검수

- Current: 세션·가든 도구의 Pi 연결과 합성 세션 과제에서의 효용은 확인했고, 실제 세션 주제 검색과 순위 개선 효과는 미확인이다.
- **다음 한 수 (세션 검수):** Andenken 코디와 개선 조건이 발동할 수 있는 독립 평가를 먼저 고른다. 같은 DB·검색 예산에서 첫 근거 노출과 최종 판단·인용을 분리한다. 비공개 세션은 외부 모델에 넘기지 않는다. `tests/memory-task-eval/README.md`가 재실행 진입점이다(`d13308c`, `a5b3bc3`; Andenken `ca4ccca`). v2는 이번 순위 변경을 구조적으로 판별할 수 없어 미실행·비공개 보존했다. 무회귀로 읽거나 반복 실행하지 않는다.
- **별도 OpenClaw 레인:** Oracle6f의 정책 검토 회신을 받아 bbot/mini의 의도된 eligibility·watch mount·lazy manager/trigger와 실제 지연을 구분한다. 재검수/강제 reindex/서비스 restart부터 하지 않는다. 11.4 gpt 새행은 관측됐으므로 전체 생산 동결로 판정하지 않는다. 운영 전환·자동 색인·게시·삭제는 별도 승인.
- **닫힌 확대 검수:** `.agent-reports/20261117-openclaw-producer-quality/{FINAL-E2E,EXPANDED-RESULT}.md`가 원문. 초기10질문은유리한서지장르였고,추가22질문은한query embedding을FTS/vector/hybrid에재사용했다. KEPT/SAID·4agent의회수와항목별leg보완을관측했지만조사형·긴꼬리miss가남았다. 일반적합격/문서-query정렬전체인증아님. 확대22calls/817보고tokens/재시도0·env단가약$0.0000082,실청구미확인. 시간표시는index/update time으로additive수선했고기존updated_at키/검색정책/DBschema는유지;owner877이최종3파일source diff와worker회귀영수증을맡는다. 이번GLG요청은양쪽commit/push이며배포·새운영수선은별도다.
- **복사 실험 경계:** 원본contenthash전후불변은관측했으나unshare-rn/env-i/pathguard만으로production경로·credentials가숨겨지거나kernelRO가되지는않았다. 요청한격리계약미달(deviation),실험결과는한정진단으로만보존한다. 6.45s→0.055s는첫openwarmup이섞인표본관측이며production속도보장아님. 적격재실험·생산optimize/FTS변경은새격리/범위GO가필요하다. 원문·DB·보존사본삭제0,강제임베딩/재시작0.
- **11/16 닫힌 배치:** 이번 세션 범위(B 후보 → 노트북·Oracle sessions 채택 → OpenClaw import·게시 → G8)는 닫혔다. 수동 증분·gather·`--global`·유료 호출은 실행 0. Sessions reversal 창은 합의된 계약대로 G8 warm 해제(17:55)에 이미 닫혔다. 다음 Pi 세션의 local warm은 새 행을 추가할 수 있으며, 되돌리기는 GLG 결정의 별도 수동 작업이다. 11/16 완료는 다음 유료 증분의 범위·비용 승인까지 뜻하지 않는다. 이후 sync/`--global`은 기존 authority·요청 범위를 따르며, 새 파서·정책 또는 미확인 backlog의 첫 사용은 전체 작업량·비용 확인과 GLG 수락이 별도다. Git 반영 여부는 GLG 결정. 후속은 아래 OpenClaw 남은 경계와 보존물 정리 판단.
- **동결:** `.agent-reports/20261116-authority-first-use/adoption/generation.json` SHA **`30a1741b6f19252d75d503393e69ae3e7b662ded4467636aa7ba04a5eac67192`**. 옛 `2343aa2d…` 사용 금지. `TEMP-FIX-RESULT.md`·`TEMP-FIX-CLOSURE.md`·`AMENDMENT-RESULT.md`가 코드/운영 원문이다.
- **닫힌 sessions 실행:** G5/G9 양쪽 check→apply→nativeverify→inspect는 이미 끝났으므로 재실행하지 않는다. Oracle실행세대SHA `fe04c17c3d1b81fa7e5df8680e8bf3e18f67a21a71ff0c3fa84d34dc99cb8ba6`. FreshCLI 검수는133711/4096/dup0/orphan0이며 full FTS/semantic·장수cachedreader는인증하지않았다. PID1461537/a30dda 상관은 owner resume영수증에대한68bd94보고를6f에게상속했고, 개인hold 자기보고도교환전도착했다. 전호스트census/FD폐쇄증명아님.
- **실패:** source/input/생산 메타 drift·busy/stale·용량·검수 오류는 즉시 중단. 자동 rollback·resume·KEPT lock 삭제/회수 금지. 원문·annex·기존 DB·후보 증거·옛 checkpoint를 보존한다. 노트북과Oracle 실제 실행 영수증을 모두 인수했다.
- **warm 복귀:** 공유 warm hold는 G8에서 해제됐다(위 6). lock 파일 `/run/user/1000/session-memory-warm.lock`(ino258)은 보존했고, 다시 일반 warm 경로가 쓴다. tmux pane %85는 dead pane으로 남아 있고 닫지 않았다. 첫 warm 증분의 대상은 오늘 P3 gather 이후 새 세션분으로 작을 것으로 보지만 미측정이다. 파서·정책을 또 바꾸면 memory-sync SKILL의 첫 사용 비용 gate가 그대로 적용된다.
- **후보/입력:** 원래target `~/.local/state/andenken/candidates/20261116-control-v1-b`의 dataset은 양쪽live로 이동했고 root4메타/형제location record만 남아 있다(build resume 금지). Code `71e77ca`, corpus `cdc320a5`, plan SHA `467d1474…ec147b`. `B-measure.json`·`post-B-freeze.txt`가 행수/manifest/메타 바인딩 정본이다. 이 동결 세대의 원문 증거는 재작성하지 않는다. 정상 복귀 뒤의 증분/gather는 기존 authority·비용 규칙을 따르는 다음 세대 작업이다. 이미 입수된 closed durable103행만 포함했으며 live SQLite를 수집하지 않았다.
- **OpenClaw 남은 경계:** 11/16의 v2026.11.3 import·게시는 완료(위 5). 당시 status는 unknown(CLI offline ownership 거절, `memory.status`는 쓰기 init 경로라 호출0)이었고 identity/dirty/coverage/semantic 품질은 미확인, prune 보류로 v5+v6 중복을 보존했다. 당시 FTS indexed1047/unindexed10265·native health query 통과는 tail 전체 BM25 coverage 증명이 아니다. 11/17 GLG가 Oracle OpenClaw 11.4 업그레이드를 보고했으며, 새 버전의 상태/CLI/RPC/FTS는 아직 검수하지 않았다. 옛 거절·쓰기 경로 판정을 11.4 현행 사실로 재사용하지 않는다. prune/compact/FTS 재색인·upstream index·Gateway 정지는 별도 요청. `OPENCLAW-AUDIT.md`·`adoption/OPENCLAW-APPLY-REVIEW.md`는11/16판독 원문이다.
- **보존물(삭제 0):** laptop/Oracle `retained/20261116-control-v1-b-before`(옛 sessions DB·원메타·journal), `retained/20261116-openclaw-before`(양쪽 옛 openclaw.lance; watermark·staging은 authority 사본에만 포함), 후보 root 4메타 + location record, `evidence-sonnet/`, corpus 원본·annex. 정리·삭제는 별도 GLG 요청. 새 install/build/restart·원본 삭제·추가 sibling/retire 없음.

# READ — 다음 세션의 원문

- `.agent-reports/20261116-authority-first-use/`: `G5-ACTUAL-GO.md`(최신 승인), `G5-PREPARATION-GO.md`(이전 준비 한정), `B-BUILD-RESULT.md`, `adoption/TEMP-FIX-CLOSURE.md`, `evidence-sonnet/`의 명령·검수·freeze 원문. Host-local/private이며 공개 릴리즈에 첨부하지 않는다.
- Andenken `NEXT.md`와 authority `.claude/skills/andenken-embed/SKILL.md`; 이 집 `skills/memory-sync/SKILL.md`는 얇은 소비자 포인터다.
- 닫힌11/9 운영 원문은 `.agent-reports/20261109-two-lanes/CLOSEOUT.md`와 `~/.private-work/precheck-20261109/`. 오늘 후보와 과거 양host 운영 완료를 섞지 않는다. 이력은 CHANGELOG와 Git에 남겼다.
