# 미결 결정 — 현우가 정해야 진행되는 것들

기획봇이 채우기 전에, 파이프라인 구조를 가르는 결정들을 먼저 적어둔다.

---

## D-1. 2D 스켈레톤 애니메이션: Spine vs Unity 2D Animation ✅ 결정 = Unity (2026-08-03)

> **검증 통과.** `SpriteBones_SurviveReimport` (Assets/Tests/EditMode/SpriteBonePersistenceTest.cs) — 0.458s, Passed.
> 스크립트로 쓴 본 2개 체인이 `ImportAssetOptions.ForceUpdate` 강제 재임포트 후에도
> 이름·부모 인덱스·length·position·rotation 전부 보존됐다.
> **커뮤니티에 있던 "에디터 스크립트 수정이 영속화 안 된다"는 우려는 우리 경로에서는 해당 없음.**
>
> 핵심 조건: `provider.Apply()`만으로는 디스크에 안 내려간다. `EditorUtility.SetDirty(importer)` +
> `importer.SaveAndReimport()`까지 해야 `.meta`에 박힌다. 어댑터 구현 시 이 순서를 지킬 것.
>
> 이 테스트는 **지우지 말 것** — 게이트에 남아 있어야 Unity 업데이트로 깨질 때 즉시 잡힌다.
>
> **결론: Spine 라이선스 구매 불필요. 게임은 Unity 2D Animation으로 간다.**
> spine-ai는 듀얼 타깃 유지(Spine 출력은 검증 자산·포트폴리오용으로 남김).

### 아래는 결정에 이르기까지의 조사 기록

**왜 지금 정해야 하나**: 아트 파이프라인의 출력 포맷이 갈린다. 나중에 바꾸면 리깅 결과를 전부 다시 만들어야 한다.

### A. Spine (`../spine-ai` 파이프라인 그대로)
- spine-ai가 이미 Spine JSON을 뽑는다. 프로 리그 대비 본 각도 평균 3.4° 검증 완료.
- BVH 모캡 리타게팅·프롬프트→모션·IK 발접지 전부 여기 붙어 있다.
- ⚠️ **라이선스**: Spine Runtimes 라이선스는 *"each user of the Products must obtain their own Spine Editor license"*를 요구한다.
  현우는 현재 트라이얼(`C:\Users\hyunw\SpineTrial`, export 불가)이다.
  → 게임을 배포하려면 **Spine Editor 라이선스 구매 필요**(Essential/Professional).

### B. Unity 2D Animation (`com.unity.2d.animation` 12.0.2)
- **이미 설치돼 있다.** `com.unity.2d.psdimporter` 11.0.1 도 함께.
- 무료. 추가 라이선스 없음.
- PSD Importer + Skinning Editor가 **메시 자동 생성 + 본 바인딩 + 가중치 자동 할당**까지 한다
  (Spine에는 없는 기능). 대신 **본 생성이 수작업**이라 레이어 많은 캐릭터는 클릭이 폭증한다.
- 즉 Unity가 약한 지점(본 생성 자동화)이 정확히 spine-ai가 잘하는 지점이다.

### 판단 재료
- **포트폴리오 목적**이면 Spine이 업계 표준이라 유리하다(네오플 등 2D 게임사).
- **비용/배포 목적**이면 Unity 2D Animation이 0원이다.
- spine-ai가 Unity 포맷으로도 출력하게 만드는 선택지가 있으나, 그건 spine-ai 쪽 작업이라
  이 게임의 일정과 분리해서 판단해야 한다.

### 조사 결과 (2026-08-03) — Unity 경로는 열려 있다. 단 병목이 하나.

**데이터 모델은 Spine과 Unity가 크게 다르지 않다.** 둘 다 "본 계층 + 스킨드 메시 + 회전 키프레임"이다.

| spine-ai 산출 | Unity 대응 | 이식 난이도 |
|---|---|---|
| 본 계층·배치 (PCA 축, 관절 검출) | `SpriteBone[]` (부모 인덱스/position/rotation/length) | 개념적으로 1:1 |
| 메시 + 가중치 | Sprite vertices/indices/boneWeights | 1:1 |
| 애니메이션 (절차적·BVH 리타게팅·IK 접지) | `AnimationClip` + Transform 커브 | **가장 쉬움** |

즉 spine-ai의 핵심 가치(자동 본 배치, 모캡 리타게팅, 프롬프트→모션)는 **포맷 독립적**이라 보존된다.

**진짜 병목은 포맷이 아니라 쓰기 경로다.**
- Spine: Python이 JSON 파일 하나 쓰면 끝. spine-ai가 이미 그렇게 한다.
- Unity: **Editor 전용 C# API**를 거쳐야 한다 (`ISpriteBoneDataProvider`, `SpriteDataAccessExtensions.SetBones/SetBindPoses`).
  → Python이 파일을 직접 못 쓴다. `Python → 중간 JSON → Unity Editor 임포터(C#)` 로 한 단계 늘어난다.
  → 다만 **mcp-unity를 붙였으므로 그 임포터를 MCP로 호출할 수 있다.** 구조적으로는 맞물린다.

⚠️ **선행 검증 필수 (반나절 시간 박스)**: 커뮤니티에 *"에디터 스크립트로 바꾼 본/가중치를 영속화하는 데 어려움을 겪었다"* 는 보고가 있다.
`SetBones()`로 쓴 본이 **재임포트 후에도 살아남는지**를 먼저 확인할 것. 이게 안 되면 Unity 경로 전체가 무너진다.

**테스트 자산은 이미 있다** — Unity 2D Animation 샘플의 `Boris.psd`, `Plunkah.psd`. Unity 자체 배포물이라 라이선스가 깨끗하고, 2D 스켈레탈 리깅용으로 만들어진 레이어드 캐릭터다. 이전 세션에서 spine-ai 입력으로 이미 써봤다.

### 권고: Unity 2D Animation. 단 spine-ai의 Spine 출력은 버리지 않는다(듀얼 타깃).
- 게임 = Unity 경로 (라이선스 0원)
- spine-ai = Spine 출력 유지. 검증 자산(프로 리그 대비 3.4°, 210 테스트)이 전부 Spine 기준이고,
  Spine 트라이얼은 **import가 되므로** 검증은 계속 가능하다(막힌 건 export뿐).
  포트폴리오로서 "업계 표준 포맷 지원"이라는 신호도 남는다.

**결정**: <미정 — 현우. 위 선행 검증 결과를 보고 확정 권장>

---

## D-2. 게임 정의 자체 ⚠️ 미결
`memory/Brief.md`가 플레이스홀더다. 기획봇 1호 작업으로 초안을 받고 현우가 확정한다.
비목표(하지 않을 것)를 반드시 포함시킬 것 — 여기가 비면 범위가 무한히 샌다.

**결정**: <미정 — 현우>
