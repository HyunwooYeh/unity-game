# Log (append-only)

> `Context.md`에서 이관된 세부 이력. 최신을 위에 추가. 삭제하지 않는다.

## 2026-08-04 (16) — 검수 사이클 3바퀴 + 디스패처 조용한 실패 차단
- **kanban 3태스크 연속 완주**: `t_3d2f2dcf`(MVP 초안) → `t_b624eee3`(반려 3건 보강) → `t_dabfc405`(조건부 3건 해소). 전부 수동 dispatch, 복붙 0회.
- **검수 판정 추이**: 반려 → 조건부 → (재검수 대기). MVP 스펙 3,136 → 7,237 → 9,412자.
- **★디스패처 조용한 실패 차단 추가**: agy가 `exit 0` / stderr 빈 채 stdout만 `"Error: Agent execution terminated due to error."` 를 반환한 사례 실측. 형태 검사(중복·절단·빈값)를 전부 통과해 성공으로 넘어갔다 — **아침에 `gate.ps1`에서 고친 것과 같은 부류를 몇 시간 뒤 디스패처에서 반복.** `looks_like_error()` 추가해 실패로 뒤집고 폴백 유도. 테스트 12/12.
  - 실측 확인: 새 검증 작동 → 폴백(`Gemini 3.5 Flash High`) 29s 성공.
  - **원인은 일시적**: 같은 브리프 재시도 2회 모두 3.1 Pro로 성공(33.8s / 86.2s). 크기 가설도 기각(최대 20.6KB 브리프는 성공, 실패한 건 11.7KB). 오늘 3.1 Pro 7회 중 1회 무성 실패(~14%).
  - 교훈: **간헐적 무성 실패는 재현이 안 되므로 검증 없이는 계속 샌다.**
- **`agent-harness` 자체 git 생성**(`1693f87`). 그동안 홈 디렉터리 git에 얹혀 전체가 버전 관리 밖이었다. 시크릿(`secrets.local.ps1`)·`.venv`(220MB) 제외, 53파일 2,850줄.
- 기획봇이 검수 지적을 산술로 처리한 사례: 9키 바디 확정 → "불일치 2개 = 22.2% 관용" 계산 → 통과 기준을 1개 이하(88.9%)로 **스스로 조정**. 지시는 "재검토하라"였고 숫자 변경은 봇 판단이다.
- `초기값` 표기 규약 도입: 실측 근거 없는 설계 파라미터를 확정 스펙과 구분해 표기.

## 2026-08-04 (15) — kanban 첫 dispatch + 기준 지시문 검수
- **kanban 수동 dispatch 성공.** `t_3d2f2dcf`: `created(ready) → claimed(lock) → spawned(pid) → heartbeat×2 → completed`, 102s. `docs/MVP-keyboard-workshop.md` 생성. **Slack·멘션·복붙 없이 봇에 일이 들어갔다.**
  - `--workspace`는 접두사 필수: `dir:` / `worktree:` / `scratch`. 실수로 리포를 직접 건드리는 것을 막는 설계.
  - **Gemini는 kanban에 배정 불가** — 배정 대상은 Hermes 프로필뿐(현재 `default` 하나). → **kanban = 생산 라인, `call_worker.py` = 검수 라인**으로 역할 분리.
- **★기준 지시문 자체를 검수했다** (`docs/REVIEW-planning-framework.md`). 대상은 게임 기획서가 아니라 현우가 준 "기획력=근거" 정의.
  - **결정적 지적**: *"예측 수익까지 나와야 한다"는 압박이 AI에게 가짜 통계·거짓 수익 예측을 지어내게 만든다.* → **오늘 실제로 그렇게 됐다.** 20:44 지시 → 20:50 `DAU=CCU×50`·`ARPDAU 0.2/1/3`·"1% 흡수"·월 $525~157,500 표 → 12:35 검수 "방어 불가능한 낙관". **현우가 요구한 것이 현우가 답답해한 산출물을 만들었다.**
  - 빠진 축: **1인 개발 실행 가능성(Feasibility)**. 첫 검수의 "Ctrl+Z/Alt+Tab은 1인 개발 코스트 과소평가" 반려가 이 구멍에서 나왔다.
  - 빠진 축: PC 유즈맵→Roblox 이식 시 입력 장치만 보고 **유저 연령·호흡·숏폼 템포**를 놓치게 함.
- **`.claude/agents/game-planner.md`에 상시 제약 3개 반영** — 매 세션 자동 적용되므로 Slack에서 되풀이할 필요 없음. 낡은 검수 호출 경로(`agy_call.py --model`)도 디스패처로 교체.
- **의미**: 검수 축이 *사람의 지시*를 검수해 결함을 찾은 첫 사례. 사람이 시스템을 고치는 방향에서 **시스템이 사람의 입력을 고치는 방향**이 생겼다.

## 2026-08-03 (14) — 검수 축 첫 실행 + 규약 변경
- **검수 축이 처음으로 실제로 돌았다.** `Gemini 3.1 Pro (High)` 50s, `write_policy: none`, fallback 미사용. 대상: `ROBLOX-MARKET-DUE-DILIGENCE.md`. **판정: 반려**, 5개 기준 전부 `[문제]`.
- **치명적 지적(나도 기획봇도 못 잡음)**: 파생작 이름이 전부 `+1 Speed`/`+1 Jump` — 성공 동력은 키보드 테마가 아니라 **방치형 성장 루프**다. 그걸 빼고 퍼즐로 바꿔놓고 수요는 그대로 온다고 계산했다. 장르 치환 오류.
- 산출물: `docs/REVIEW-roblox-due-diligence.md`.
- **규약 변경(현우 승인)**: `CLAUDE.md` 소유 영역에 **검수** 행 추가. `docs/REVIEW-*.md`는 검수자 전용, 생산자 덮어쓰기 금지. 반려 = 미완료. 반박은 `docs/REBUTTAL-*.md`로 분리.
  → log.md가 규약을 실제로 바꾼 **첫 사례**. 그동안은 쌓이기만 했다.
- 확인된 제약: **봇 자기 메시지는 에이전트를 트리거하지 않는다**(`hermes send`로 올린 글엔 기획봇이 반응 안 함). 트리거하려면 사람 계정의 `@hermes` 멘션이 필요하다.

## 2026-08-04 (15) — 키보드 장르 포화도 56개 실측 반영
- 현우 지시: `docs/DATA-keyboard-genre-saturation.txt` 읽고, 56개 중 41개(73%)가 500 CCU 미만인 점, 비-`+1` 키보드 게임도 1k~8k를 먹는 점, `+1 Keyboard Escape` 변종이 이미 붐비는 점을 반영해 후보를 하나로 재선정.
- 데이터 확인: 키보드계 56개 / 총 CCU 225,434 / 10k+ 2개가 CCU 79.4% 점유 / <500 41개가 개수 73.2%.
- 재검토 문서 작성: `docs/REASSESS-keyboard-genre-saturation.md`.
- 결론: `+1 Key Power Keyboard Escape`는 폐기/보류. 1순위는 **Clean Your Keycaps 인접 공간**.
- 새 후보: `Keyboard Workshop` — 키보드를 청소·칠하기·튜닝해서 주문을 처리하는 ASMR/제작/꾸미기 게임. 목표는 300 최소 유의미, 500 1차 성공, 1.5k~2.5k 강한 성공, 8k 근접 대박 후보로 재설정.

## 2026-08-03 (14) — Roblox due diligence 검수 반려 대응
- 현우 지시: `docs/REVIEW-roblox-due-diligence.md` 독립 검수 반려를 읽고, 별도 문서로 반박/수정. 검수 파일은 덮어쓰지 말 것.
- 검수 핵심: 실측 파생작은 전부 `+1 Speed / +1 Jump` 성장 루프인데, 기획안은 성장 루프를 빼고 퍼즐 오비로 장르를 바꿨다는 지적.
- 대응 문서 작성: `docs/RESPONSE-roblox-due-diligence-review.md`.
- 판정: **반려 수용 + 후보 수정**. 기존 `키 입력 퍼즐 오비`는 방어 불가.
- 수정 후보: `+1 Key Power Keyboard Escape` — `+1 성장 + 달리기/점프 + 키보드 탈출` 코어를 유지하고, 차별화는 특수 키 능력/키캡 수집/가벼운 장애물 변주로 제한.
- 수익표는 착수 근거가 아니라 사후 감도표로 격하. 목표 근거는 파생작 실측 CCU 2,253/5,623/8,717/11,232와 500 CCU 검증 → 2.5k CCU 도달 여부로 재정의.

## 2026-08-03 (13) — ROBLOX-MARKET-DUE-DILIGENCE 표기/계산 정정
- 현우 지시: `ROBLOX-MARKET-DUE-DILIGENCE.md`에서 `[실측]`과 `[추정]` 분리, `DAU=CCU×50` 근거 명시, 244k가 평균/피크인지 구분, "1% 흡수" 대신 파생작 실측 CCU를 목표 근거로 변경.
- 수정 완료: 표기 규칙 추가(`[실측]`, `[실측 스냅샷]`, `[추정]`, `[해석]`).
- 244,614 CCU는 평균/피크가 아닌 **API 호출 시점 스냅샷**으로 명시하고 수익 계산에서 제외.
- DAU 환산 근거: `DAU ≈ 평균 CCU × 1,440분 / 1인당 일평균 플레이시간`; `×50`은 28.8분 가정. 실제 전까지 `×30~×100` 감도.
- 목표 근거를 원본 1%가 아니라 파생작 실측 2,253/5,623/8,717/11,232 CCU 및 목표대역 2.5k~15k로 변경. 수익표도 2.5k/5k/10k/15k 평균 CCU 기준 재계산.

## 2026-08-03 (12) — 근거 기반 Roblox/유즈맵 시장 메모
- 현우가 "기획력=근거"라고 지적. 장르 규모, 예측 수요, 예측 수익, 플랫폼 입력 장치까지 포함해야 한다고 피드백.
- Roblox 공개 API를 직접 호출해 `top-playing-now`, `top-trending`, 검색어별 CCU/좋아요율을 수집.
- 문서 작성: `docs/ROBLOX-MARKET-DUE-DILIGENCE.md`.
- 핵심 실측: `+1 Speed Keyboard Escape` 244,614 CCU / 좋아요율 97.4% / Top Playing Now 상위권. `keyboard escape` 파생도 2k~11k CCU 존재.
- 결론 변경: 1호 추천은 `키보드 탈출` 카피가 아니라 **키 입력이 맵을 바꾸는 퍼즐 오비**. 2순위는 `NPC인 척 숨바꼭질`, 3순위는 유즈맵식 비대칭 디펜스.
- `엄마가 컴퓨터 끄러 온다`, 순수 `내가 친 글자가 몬스터가 된다`는 근거 부족으로 폐기/부분 기믹화.

## 2026-08-03 (12) — 툴셋 3건 + Claude 프로필 판정
- **`web` 활성화**: `disabled_toolsets`에서 제거 + `web.backend: ddgs`(DuckDuckGo, API 키 불필요) 추가. 기획봇 경쟁작 실검증이 가능해짐 — (10)번 항목의 미검증 사유가 해소.
- **`kanban` 활성화하되 자동 실행은 차단**: `dispatch_in_gateway: false` / `auto_decompose: false` / `max_in_progress: 1`. 보드·클레임·의존성은 쓰되 **워커 spawn 트리거는 사람이 쥔다**("트리거는 현우" 원칙 유지). 신뢰 쌓이면 `dispatch_in_gateway`만 올리면 됨. 참고: `kanban_*` 툴은 워커 컨텍스트(`HERMES_KANBAN_TASK`)에서만 열리므로 일반 세션 툴 목록에 안 보이는 게 정상.
- **★Claude를 Hermes 프로필로 쓰는 건 불가 판정**: `HTTP 400 — Third-party apps now draw from your extra usage, not your plan limits`. Anthropic이 서드파티 OAuth를 플랜 한도 밖(추가 과금)으로 돌렸다. Codex OAuth는 정상인데 Anthropic만 막힘.
  → **최종 배치 확정**: Claude=Claude Code(텔레그램), GPT=Hermes 프로필(Slack), Gemini=`agy` CLI. **"3개 구독 AI 한 채널 통합"은 불가능** — Discord 전환으로도 해결 안 됨.
- 프로필 이름을 `claude`→`claude-worker`로 개명: Hermes가 동명 래퍼를 만들면 Claude Code의 `claude` 명령과 충돌하고 텔레그램 봇(`claude -p`)까지 깨진다. 실제 래퍼는 생성 안 됐지만 잠복 위험 제거.

## 2026-08-03 (11) — 기획 튜닝 노트
- 현우 피드백: 이전 Roblox 기획들이 신선하지 않고 기획력이 약해 보인다는 지적.
- 수용: `방과후 알바왕`은 폐기, `컴퓨터 속 탈출 월드`는 보류. 둘 다 안전한 장르 스킨 수준.
- 튜닝 문서 작성: `docs/PLANNING-TUNING-NOTES.md`.
- 새 기준: 배경 스킨이 아니라 조작/규칙 자체가 콘셉트를 먹어야 함.
- 새 후보: `엄마가 컴퓨터 끄러 온다`, `내가 친 글자가 몬스터가 된다`, `내 친구가 내 키보드다`, `내 아바타가 NPC인 척 해야 한다`.

## 2026-08-03 (10) — 플랫폼 역수입 전략 메모
- 현우 의견: Roblox 핫게임만 볼 게 아니라 `키보드 탈출`류, 워3/스타 유즈맵, iOS/AOS 출시작 중에서 고르거나 Roblox 히트작을 모바일로 가져오는 방향도 고려.
- 메모 작성: `docs/PLATFORM-ARBITRAGE-MEMO.md` — Roblox/유즈맵/모바일 간 역수입 비교.
- 1차 추천을 `방과후 알바왕`에서 **컴퓨터 속 탈출 월드**로 변경. 이유: 썸네일 강함, MVP 작음, Roblox→모바일 이식 쉬움.
- 단, 현재 세션에 웹 검색 도구가 없어 `키보드 탈출` 실제 수치/구조는 미검증. 웹 도구 활성화 후 경쟁작 실검증 필요.

## 2026-08-03 (9) — Roblox 사이드 프로젝트 초안
- 현우 요청: "로블록스로도 돈 많이들 벌던데 기획 하나 사이드 프로젝트 느낌으로 해볼래?"
- 초안 작성: `docs/ROBLOX-SIDE-PROJECT.md` — **방과후 알바왕**. Roblox용 `Simulator/Tycoon + 방 꾸미기 + 친구 과시` 구조.
- Unity 본 프로젝트와 별도 실험으로 정의. 아직 개발·아트 핸드오프 없음 — 현우가 방향 승인 후 진행.

## 2026-08-03 (8) — 기획봇 파일 툴 복구 + Hermes 재발견
- **기획봇이 파일을 못 읽던 원인 확정**: `config.yaml`의 `agent.disabled_toolsets`에 있던 **`coding`** 한 줄. `read_file`/`write_file`/`patch`/`search_files`/`terminal`이 `coding` 툴셋에도 속해서, disabled가 enabled를 이기며 전멸했다. 7월 "Blank Slate" 설정 잔재. 제거 후 8개 툴 복구 확인.
- **함정**: `hermes tools --summary`는 `platform_toolsets`만 보고 `disabled_toolsets`를 반영하지 않는다. CLI가 "enabled ✓"라 해도 런타임엔 없을 수 있다. 게이트웨이는 quiet_mode라 툴 목록을 로그에 안 찍어서 소스 추적이 필요했다.
- **2단계 검증이 값을 했다**: "읽고 요약만" → 봇이 읽은 척 안 하고 "파일 도구가 없다"고 정직 보고. 한 번에 시켰으면 가짜 파일이 나왔거나 원인을 못 찾았다.
- **★Hermes에 다중 에이전트 오케스트레이션이 내장돼 있음을 뒤늦게 발견**(현우 지적). `kanban` = SQLite 보드 + 프로필 간 공유 + 원자적 클레임 + 격리 워크스페이스, `kanban swarm` = workers→verifier→synthesizer. 오늘 손으로 만든 `handoff/from-*.md`·소유영역·디스패처와 거의 겹친다. **확인 없이 병렬 시스템을 만든 것.** 단 `kanban`도 disabled 상태이고, 켜면 dispatcher가 자동 spawn하므로 "트리거는 현우" 원칙과 충돌 — 별도 결정 필요.
- 아직 안 켠 툴셋: `web`(기획봇 경쟁작 조사에 필요), `kanban`, `delegation`, `memory`, `todo`, `project`, `search`.

## 2026-08-03 (7) — D-1 결정: Unity 2D Animation ✅
- **`SpriteBones_SurviveReimport` Passed (0.458s)** — 스크립트로 쓴 본 2개 체인이 강제 재임포트 후에도 이름·부모인덱스·length·position·rotation 전부 보존. 게이트 total=2 passed=2.
- → **Spine 라이선스 구매 불필요.** 게임은 Unity 2D Animation 경로. spine-ai는 듀얼 타깃 유지.
- 어댑터 구현 시 필수 순서: `SetBones()` → `provider.Apply()` → **`EditorUtility.SetDirty(importer)` + `importer.SaveAndReimport()`**. `Apply()`만으로는 디스크에 안 내려간다.
- 이 테스트는 영구 회귀 테스트로 남긴다 — Unity 업데이트로 깨지면 즉시 잡힌다.
- 덤: `Unity.2D.IK.Runtime` 존재(spine-ai의 IK 발접지도 옮길 자리 있음), `Unity.2D.Animation.Samples.*` 존재(Boris.psd·Plunkah.psd를 Package Manager > Samples로 정식 확보 가능).

## 2026-08-03 (6-b) — MCP가 안 붙은 진짜 이유
- `.mcp.json`은 **프로젝트 스코프**라 Claude Code가 시작된 디렉터리에서만 찾는다. 이 세션은 `Projects\`에서 열려 `Projects\unity-game\.mcp.json`을 볼 수 없었다.
- **재시작만으로는 안 붙는다 — 새 세션을 `unity-game\`에서 열어야 한다.** 프로젝트 스코프 MCP는 첫 사용 시 승인 프롬프트가 뜬다(정상).

## 2026-08-03 (6) — Unity MCP 연결
- Package Manager UI 대신 **`Packages/manifest.json`에 git URL 직접 추가** → `Unity -batchmode -quit`로 해석. 클릭 없이 설치됨(`com.gamelovers.mcp-unity@bbfb1c068151`).
- **패키지 설치 ≠ 사용 가능** — `Server~`는 TypeScript 소스라 `npm install && npm run build`가 필요하다(532 패키지, 13s). 셋업 스크립트가 이걸 자동 복구하도록 넣음: `Library/PackageCache`는 gitignore + 재생성 대상이라 캐시가 지워지면 빌드도 날아간다.
- `.mcp.json` 작성 완료, 경로는 **상대경로**(공개 리포에 로컬 절대경로 안 남게). 재실행 멱등성 확인.
- 구조: MCP 클라이언트 ⇄ stdio ⇄ Node 서버 ⇄ **WebSocket `ws://localhost:8090/McpUnity`** ⇄ Unity Editor.
  즉 Unity에서 `Tools > MCP Unity > Server Window > Start Server`를 눌러야 실제로 붙는다.
- 함정 기록: Git Bash 경로(`/c/...`)를 Windows Python에 넘기면 못 읽는다. `ls`는 되는데 python은 실패 → Windows 경로 사용.

## 2026-08-03 (5) — 게이트 1 실검증 통과
- `=== GATE PASSED ===` exit 0. **EditMode total=1 passed=1 failed=0**. asmdef 인식·수집·실행 전 구간 확인.
- **`&` 연산자는 Unity.exe를 기다리지 않는다** — GUI 서브시스템 실행 파일이라 즉시 반환하고 `$LASTEXITCODE`가 빈다. 게이트가 Unity 작업 중에 혼자 실패 판정했다. 조건이 조금만 달랐으면 **아직 도는데 PASS를 찍었을** 버그다(제4원칙이 거짓말하게 됨). → `Start-Process -Wait -PassThru`의 `.ExitCode`로 교체.
- 조용한 성공 차단 2겹 추가: exit 0인데 결과 XML 없으면 실패 / `total==0`이면 실패.
- 게이트 2(빌드)·3(spine)은 아직 SKIP — BuildScript.cs 미작성, Spine 에셋 없음.

## 2026-08-03 (4) — Unity 오픈 / 게이트 배선
- **Hub가 옛 경로를 기억하고 있었다** — 폴더를 옮겨도 Hub 목록은 안 따라온다. Unity가 빈 `GitHub\unity-game`을 열어 기본값 프로젝트(URP 아님, 빈 manifest)를 새로 생성했다. Hub에서 제거 후 새 경로 재등록으로 해결, 옛 폴더 삭제. 진짜 프로젝트는 무손상.
- Unity가 `.meta` 전부 생성(Art/Audio/Prefabs/Scripts/Tests + asmdef + 스모크 테스트). 컴파일 에러 0.
- **`.ps1`은 UTF-8 BOM 필수** — BOM 없이 쓰면 PS 5.1이 cp949로 읽어 한글 주석에서 파서 에러. `gate.ps1`·`setup-unity-mcp.ps1` 둘 다 BOM 추가로 수정.
- `gate.ps1`에 **에디터 실행 중 가드** 추가 — 배치모드는 `Library` 락 때문에 에디터가 열려 있으면 못 돈다. 실측으로 가드 작동 확인(PID 30840 감지).

## 2026-08-03 (3) — Unity 프로젝트 병합
- 현우가 Unity Hub로 `C:\Users\hyunw\GitHub\unity-game`에 생성(6000.2.10f1 / Universal 2D / GitHub 연결 / LFS 미사용 / 공개).
- **`Projects\unity-game`으로 합침** — 규약 파일들이 `../spine-ai`, `../agent-harness/...` 상대경로를 쓰므로 `GitHub\`에 두면 전부 깨진다. Hermes `terminal.cwd`도 이미 이 경로.
- **대소문자 충돌**: Unity는 루트에 `Assets/`를 강제하는데 스캐폴드가 `assets/`를 썼다. Windows는 둘을 같은 이름으로 봐서 `mv`가 `assets/Assets`로 중첩시킴. → 스캐폴드 쪽을 **`art/`로 개명**하고 참조 5곳(CLAUDE.md·game-art.md·from-art.md·README.md·gate.ps1) 수정.
- `.gitignore` = Unity 표준(github/gitignore, CC0) + 프로젝트 고유 섹션 병합, 120줄.
- remote origin = https://github.com/HyunwooYeh/unity-game.git. 양쪽 다 커밋 0개였어서 병합이 무손실.
- 빈 폴더(art/raw, art/spine, docs)에 `.gitkeep` — git은 빈 디렉터리를 안 남긴다.
- 잔여 `GitHub\unity-game`에는 Library/Logs/Temp(2.7GB, 재생성 가능)만 남음.

## 2026-08-03 (2) — Hermes/Slack 검증
- `hermes tools --summary`: Slack에 file/terminal/image_gen/vision 활성 확인. `platform_toolsets.slack: [hermes-slack]`은 별칭이고 `resolve_toolset()`이 확장 → 기획봇 파일 쓰기 가능(앞선 "file 툴 없음" 판단은 오판).
- **`hermes send` 발견** — 게이트웨이/LLM 없이 기존 봇 토큰으로 Slack·텔레그램 전송, `MEDIA:<path>` 첨부. 별도 Slack 업로드 유틸과 신규 Slack 앱이 모두 불필요해짐.
- `terminal.cwd: .` → `C:/Users/hyunw/Projects/unity-game` (백업 config.yaml.bak.20260803_112418). `TERMINAL_CWD`는 게이트웨이 시작 시 1회 브리지되므로 재시작 필요 → `hermes gateway restart` 완료(PID 28844, Slack Socket Mode 연결 확인).
- **자동시작 이중화 발견·해소**: 작업 스케줄러 `HermesGateway`(start_gateway_hidden.vbs)와 Startup 폴더 `Hermes_Gateway.vbs`가 둘 다 게이트웨이를 띄운다. 동시 기동 시 Socket Mode 이벤트가 라운드로빈으로 갈린다 → 스케줄러 쪽 재-Disable, Startup 항목만 유지.

## 2026-08-03
- 리포 생성. 자체 `git init`(branch=main) — 홈 디렉터리 `C:\Users\hyunw\.git`에 딸려 들어가는 것을 막기 위함.
- 규약 확정: 소유 영역 분리 + `handoff/from-*.md` 단방향 쓰기(충돌 구조적 차단).
- 완료 게이트를 Playwright(하네스 원본) → Unity 배치 테스트/빌드 + `spine-ai validate`로 교체.
