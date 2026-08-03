# unity-game

세 봇(기획·개발·아트)이 공유하는 Unity 2D 게임 리포. 운영 규약은 [CLAUDE.md](CLAUDE.md).

> 폴더명은 임시다. 게임 이름이 정해지면 rename (자체 git이라 안전).

## 구조

```
docs/       기획 산출물 (기획봇만 씀)
art/        아트 원본·Spine 출력 (아트봇만 씀). Unity의 Assets/ 와 충돌해서 이름을 뗐다
Assets/     Unity 프로젝트 (개발봇. Art/·Audio/ 만 아트봇)
tools/      게이트 스크립트 (개발봇)
handoff/    봇 간 인계 — 각자 자기 파일에만 씀
memory/     Brief(현우) · Context · log
```

## 봇 간 소통

```
        기획봇 (Slack/gpt-5.5)
              │ docs/ 에 스펙 작성
              ↓
        handoff/from-plan.md   ← 경로만 넘긴다
              │
      ┌───────┴───────┐
      ↓               ↓
  개발봇(텔레그램)   아트봇(텔레그램 명령 / Slack 확인)
      │               │
 from-dev.md      from-art.md
      └───────┬───────┘
              ↓
           현우 (트리거·승인)
```

**봇이 봇을 직접 호출하지 않는다.** 파일로 전달하고, 실행 트리거는 현우가 준다.
자기 파일에만 쓰므로 동시 편집 충돌이 구조적으로 일어나지 않는다.

## 지금 상태

- 스캐폴드만 존재. **Unity 프로젝트 본체 없음** → [tools/README.md](tools/README.md)
- `memory/Brief.md` 미작성 → 기획봇 1호 작업
- 게이트 1·2 미검증
