# 미결 결정 — 현우가 정해야 진행되는 것들

기획봇이 채우기 전에, 파이프라인 구조를 가르는 결정들을 먼저 적어둔다.

---

## D-1. 2D 스켈레톤 애니메이션: Spine vs Unity 2D Animation ⚠️ 미결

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

**결정**: <미정 — 현우>

---

## D-2. 게임 정의 자체 ⚠️ 미결
`memory/Brief.md`가 플레이스홀더다. 기획봇 1호 작업으로 초안을 받고 현우가 확정한다.
비목표(하지 않을 것)를 반드시 포함시킬 것 — 여기가 비면 범위가 무한히 샌다.

**결정**: <미정 — 현우>
