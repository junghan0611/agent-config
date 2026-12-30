# ORCA — 원격 작업대와 대화의 소유권 관측

[stablyai/orca](https://github.com/stablyai/orca)는 하네스벤치의 **읽기 전용 관측 대상**이다. [기존 대시보드](harness-dashboard/README.md)의 11/15 Orca 관측은 그때의 Run/Dispatch·발신자·왕복 좌표로 남겨 둔다. 여기서는 작업·좌석·대화의 소유권과, 이미 태어난 에이전트에게 말을 거는 길을 관측한다. 설치 후보 선정이나 우열표가 아니다.

## 상태 — 2026-12-30

- `[GitHub API·git 직접 확인, KST]` 데스크톱 최신 공개 안정판은 [v1.4.327](https://github.com/stablyai/orca/releases/tag/v1.4.327), 12/29 18:19 UTC 발행. annotated tag 객체 `e6162d848d42e1e087b00a9bff3cc107a63469cf`가 가리키는 소스 커밋은 `34283ef696c52425cdcc9b72a966585890ca8aef`. [v1.4.324](https://github.com/stablyai/orca/releases/tag/v1.4.324) 12/27, [v1.4.326](https://github.com/stablyai/orca/releases/tag/v1.4.326) 12/28에 이어 공개판이 나왔다. [Android 0.0.88](https://github.com/stablyai/orca/releases/tag/android-v0.0.88)은 12/30 프리릴리즈이며 데스크톱 버전과 다른 레일이다. 데스크톱 릴리즈 자산 목록에 Linux x64/ARM64 서버 및 런타임이 있다. 어느 호스트에도 설치하지 않았다.
- `[GitHub API·git 직접 확인]` 기록 시 `main` [`98ab7e4a6dcd3dffc903679e67dca6ed6cf3c48f`](https://github.com/stablyai/orca/commit/98ab7e4a6dcd3dffc903679e67dca6ed6cf3c48f), 12/30 09:11 UTC. [태그 대조](https://github.com/stablyai/orca/compare/34283ef696c52425cdcc9b72a966585890ca8aef...98ab7e4a6dcd3dffc903679e67dca6ed6cf3c48f)는 `diverged`(main 쪽 1,772 / 태그 쪽 66, merge base `79229aa712aa90d10a229679f2868f7a7120b663`). 이 수를 미출하 변경 수로 쓰지 않는다. [release-cut 워크플로](https://github.com/stablyai/orca/blob/98ab7e4a6d/.github/workflows/release-cut.yml)는 선택한 ref에서 분리된 release commit/tag를 만드는 경로를 명시한다.
- `[릴리즈 노트 READ]` 공개판은 프로젝트 없이 대화 열기, 실험적 Unified sidebar/Threads V2의 snooze·done, 워크스페이스 사이 탭/pane 이동을 제공한다고 적는다. 모바일 빠른 대화는 노트에 **예정**으로 적혀 있다. 12/30 `main`에서는 [Pi 추론 강도](https://github.com/stablyai/orca/pull/92816), [Claude compaction 결과 처리](https://github.com/stablyai/orca/pull/94493), [한국어 편집기/실행환경 문구](https://github.com/stablyai/orca/pull/94504), [답장함 나눠 읽기](https://github.com/stablyai/orca/pull/92766)를 별도 커밋으로 읽었다.

## [2026-12-30] 호스트·좌석·대화·왕복을 나눠 본다

| 축 | 문서·소스에서 본 것 | 아직 보지 않은 것 |
|---|---|---|
| 호스트와 좌석 | `[공식 문서 READ]` [일반 SSH와 Remote Orca Server](https://github.com/stablyai/orca/blob/98ab7e4a6d/docs/site/content/docs/ways-to-run.mdx)는 다른 모드다. [페어링 서버](https://github.com/stablyai/orca/blob/98ab7e4a6d/docs/site/content/docs/remote-servers.mdx)는 프로젝트·worktree·터미널·탭·계정·세션을 소유하고 다른 기기에서 UI를 붙인다. | 여러 클라이언트에서 같은 원격 대화의 자리와 실행 폴더가 서로 어긋나지 않는지 미측정. |
| 기억과 복귀 | `[공식 문서 READ]` [Session History](https://github.com/stablyai/orca/blob/98ab7e4a6d/docs/site/content/docs/agents/session-history.mdx)는 CLI 원본 기록 검색과 native resume을 구분한다. 다른 기기 검색은 옵트인이고 검색 데이터는 호스트에 남는다고 적는다. 같은 세션 ID로 다시 열기와 Chat/Terminal 보기 전환은 지원 agent·실행 호스트에 조건이 있다. | 원문 계보·권한 분리·장기 기억이 후속 행동을 바꾸는지 미측정. 세션 검색을 RLM/Andenken corpus나 pi-durable 시민 연속성과 동등하게 보지 않는다. |
| 동료를 부르는 길 | `[공식 문서 READ]` [Orchestration](https://github.com/stablyai/orca/blob/98ab7e4a6d/docs/site/content/docs/cli/orchestration.mdx)은 Run/Task/Dispatch/worker 감독과, Run 없이 기존 terminal handle 또는 `orca_session_id`로 보내는 단방향 메시지를 별도로 적는다. [PR #92766](https://github.com/stablyai/orca/pull/92766)은 한 번에 노출할 수 있는 양만 mailbox에서 넘기고 나머지를 남긴다. | GUI 없이 기존 native 에이전트로 보낸 두 모델의 왕복, 원격 장애 뒤 상대의 읽음·응답, 같은 신원으로 재개 미측정. Orca의 주소·worker 역할을 garden id·birth callback·same-id resume으로 치환하지 않는다. |
| 작업 흐름과 사람의 자리 | `[공식 문서·릴리즈 노트 READ]` 배치·과제화 전에도 프로젝트 없는 대화가 열리고, Threads의 snooze/done은 사람이 무엇을 다시 볼지 고른다. Orchestration의 decision gate는 작업 진행을 멈추는 다른 기능이다. | 탐색 대화에서 스펙과 과제 확정으로 넘어갈 때 무엇이 강제되는지, 사람 개입과 agent 자율의 경계 미측정. |
| 검증면 | `[트리/워크플로 READ]` 테스트가 [원격 workspace overlay/hand-off](https://github.com/stablyai/orca/tree/98ab7e4a6d/src/main/runtime/workspace-layout) 및 [세션 이력 프레임](https://github.com/stablyai/orca/tree/98ab7e4a6d/src/main/native-chat/agent-session-wire)에 붙어 있다. [릴리즈 컷](https://github.com/stablyai/orca/blob/98ab7e4a6d/.github/workflows/release-cut.yml)에는 dry-run이 있고, 기록 시 해당 HEAD의 [Main blocking work](https://github.com/stablyai/orca/actions/runs/52718640705) 등은 진행 중이었다. | 게이트 자체 회귀와 docs↔CLI 계약의 검출 범위는 미검증. 로컬 빌드·상류 CI 재현·벤치 실행 안 함. |

### 공개 이슈가 드러낸 경계

- `[외부 신고 READ]` [#95300](https://github.com/stablyai/orca/issues/95300): `main`에서 이동한 대화·터미널이 아직 쓰는 원래 폴더를 자동 정리가 삭제했다고 보고했다. **좌석 이동**과 **실행 폴더 소유권** 사이의 관측 후보. 자체 재현·수정 확인 없음.
- `[외부 신고 READ]` [#95267](https://github.com/stablyai/orca/issues/95267): 1.4.327에서 복제된 봇의 workspace ID가 같을 때, 살아 있는 원격 봇에 로컬 봇의 `Paused`가 표시됐다고 보고했다. **호스트+신원**이 화면과 실행에서 같은지 볼 자리다.
- `[외부 신고 READ]` [#95274](https://github.com/stablyai/orca/issues/95274): paired server로 돌아가는 답장 배치가 커지면 다른 대화의 짧은 답장도 대기한다는 `main` 로컬 합성 재현. PR #92766의 **worker가 받은 우편을 읽는 구간**과 이 신고의 **서버로 답장이 돌아가는 구간**은 다르다. [#95284](https://github.com/stablyai/orca/issues/95284)는 모바일 셀룰러에서 pairing/chat이 실패했지만 알림은 도착했다는 별도 신고다. 알림과 왕복 성공을 섞지 않는다.

`[다음 질문; 미실행]` 먼저 파일을 쓰지 않는 짧은 한 턴으로, 원격 서버의 이미 살아 있는 대화에 다른 클라이언트가 붙어 호스트·대화·발신자를 유지하면서 답장을 받는지 볼 수 있는가? 좌석 표시, 명령 접수, 응답 도착, 재연결 후 같은 대화는 각각 별도 증거다. 새 설치·계정 연결·페어링·실제 발신·운영 변경은 하지 않았다. 터미널 Core와 App의 분리 관측은 [HERDR.md](HERDR.md).
