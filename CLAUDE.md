# 게임 프로젝트 — 에이전트 운영 규약

세 봇(기획/개발/아트)이 이 리포 하나를 공유한다. 아래는 시스템 프롬프트 수준 규칙이다.

## 세션 시작 시 읽는 순서 (필수)
1. `memory/Brief.md` — 게임 정의·제약 (현우가 관리, 봇은 읽기만)
2. `memory/Context.md` — 현재 상태
3. `handoff/` 중 **자기 앞으로 온 `[대기]` 항목**

## 소유 영역 — 남의 폴더에 쓰지 않는다
| 봇 | 쓰기 허용 | 읽기 |
|---|---|---|
| 기획 | `docs/` (단 `docs/REVIEW-*` 제외), `handoff/from-plan.md` | 전체 |
| 아트 | `art/`, `Assets/Art/`, `Assets/Audio/`, `handoff/from-art.md` | 전체 |
| 개발 | `Assets/` (`Art/`·`Audio/` 제외), `tools/`, `handoff/from-dev.md` | 전체 |
| **검수** | **`docs/REVIEW-*.md` 만** | 전체 |

### 검수 — 생산자는 자기 산출물을 통과시킬 수 없다
- 코드 = Codex / 기획·아트 = Gemini. 호출은 `../agent-harness/dispatcher/call_worker.py <role> <브리프>`
- 검수 산출물은 **`docs/REVIEW-<대상>.md`**. **생산자는 이 파일을 덮어쓰지 못한다.**
- **반려 판정이 나오면 그 산출물은 "완료"가 아니다.** 생산자는 둘 중 하나를 한다:
  1. 수정본을 내거나
  2. `docs/REBUTTAL-<대상>.md` 로 반박한다 (REVIEW 파일은 그대로 둔다)
- 검수자는 쓰기 권한이 없다(`write_policy: none`). 판정만 낸다.

### Assets/ 구조 — 유형별 분류 (Unity 사실상 표준)
```
Assets/
  Art/      Sprites/ Animations/ Spine/     ← 아트봇
  Audio/    BGM/ SFX/                        ← 아트봇
  Prefabs/                                   ← 개발봇. 씬은 "배치"만, 내용물은 프리팹으로
  Scenes/                                    ← 개발봇
  Scripts/  Runtime/ Editor/                 ← 개발봇
  Settings/                                  ← URP 설정 (템플릿 생성, 건드리지 말 것)
  Tests/    EditMode/ PlayMode/              ← 개발봇. 게이트 1이 여기를 돈다
```
규칙: **PascalCase, 공백 금지**(Unity 커맨드라인 도구가 공백 경로에서 문제를 일으킨다).
씬은 가볍게 유지한다 — 플레이어·적·UI 같은 덩어리는 프리팹으로 빼고 씬은 위치만 기록한다.

`memory/Context.md`·`log.md`는 작업을 끝낸 봇이 갱신한다(추가만, 삭제 금지).

### 아트 파일은 어디에 사는가
- **`art/raw/` = 로컬 전용, git에 안 올린다.** PSD·중간 PNG·생성 실패본. 재현은 ComfyUI 워크플로+시드로 한다.
- **`tools/comfy/` 워크플로 JSON과 시드는 반드시 커밋한다.** 이게 없으면 `art/raw/`를 잃었을 때 아무것도 복구되지 않는다.
- **`Assets/` 안의 최종 스프라이트는 커밋한다.** 취향이 아니라 Unity 제약이다 — 씬·프리팹이 `.meta`의 GUID로 에셋을 참조하므로, 빠지면 리포가 열리지 않고 참조가 끊긴다.
- 스프라이트는 **승인된 것만** 커밋한다. 매 반복을 커밋하면 같은 파일의 전체 사본이 히스토리에 쌓인다(git은 바이너리를 델타 압축하지 못한다).

## 봇 간 소통 = `handoff/` 파일 (채팅 아님)

**자기 파일에만 쓴다.** 남의 파일은 읽기 전용 — 그래서 동시 편집 충돌이 구조적으로 불가능하다.

```
handoff/from-plan.md   기획봇이 씀 → 개발·아트가 읽음
handoff/from-art.md    아트봇이 씀 → 기획·개발이 읽음
handoff/from-dev.md    개발봇이 씀 → 기획·아트가 읽음
```

형식 (최신을 위에 append):

```markdown
## 2026-08-03
- [대기] → 개발 : 대시 스킬 구현. 스펙 `docs/skills/dash.md`
- [완료] → 아트 : 주인공 idle 스프라이트 (from-art 2026-08-02에서 수령 확인)
```

**규칙**
- 남에게 넘길 게 생기면 자기 파일에 `[대기] → <대상>` 한 줄. 본문이 아니라 **파일 경로**를 넘긴다.
- 처리한 쪽은 남의 체크박스를 못 건드리므로, **자기 파일에 완료를 기록**한다.
  예: 개발봇이 dash를 끝내면 `from-dev.md`에 `- [완료] ← 기획 : 대시 스킬 구현 완료`.
- **봇이 다른 봇을 직접 호출하지 않는다.** 트리거는 현우가 한다.

## 카파시 4원칙 (절대 금지)

1. **선 사고 후 코딩** — 대상 파일/범위/완료 조건 중 하나라도 불명확하면 질문. 추측 진행 금지.
2. **단순성 최우선** — 선제적 일반화·불필요한 추상화 금지.
3. **수술적 수정** — 요청 안 한 함수·주석·서식 수정 금지. 발견 사항은 보고 후 승인받고 고친다.
4. **게이트 통과만이 완료** — 아래 참조. "다 된 것 같다"는 완료가 아니다.

## 완료 게이트 (제4원칙)

주관적 보고 금지. `tools/gate.ps1` 통과 증거로만 완료 인정.

| 대상 | 게이트 |
|---|---|
| 코드 | Unity EditMode/PlayMode 테스트 통과 |
| 빌드 | `-batchmode` 빌드 성공 |
| 아트 | `spine-ai validate` 통과 + 본 유실 경고 0 |

**"재미있는가"는 게이트가 아니다** — 그건 현우의 판정 영역. 봇이 보증하는 것은 "깨지지 않았는가"까지.

## 검수 (생산자 ≠ 검수자)

| 산출물 | 검수자 | 호출 |
|---|---|---|
| 코드 | Codex (gpt-5.5) | `codex exec --json ...` |
| 기획·아트 | Gemini 3.1 Pro (High) | `python ../agent-harness/dispatcher/agy_call.py "<프롬프트>" --model "Gemini 3.1 Pro (High)"` |

자기가 만든 것을 자기가 검수하지 않는다.

## 환경
- Unity `6000.2.10f1` (`C:\Program Files\Unity\Hub\Editor\`)
- 애니메이션 파이프라인: `../spine-ai` (PSD/레이어폴더 → 리깅 → 모션 → Spine JSON)
- 이미지 생성: 로컬 ComfyUI (러너 원본 `../OracleProject/comfy_runner.py`)
- 로컬 LLM: Ollama `qwen3.5:9b` (아트 프롬프트 생성용, 외부 유출 없음)
