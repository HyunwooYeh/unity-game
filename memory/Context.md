# Context (≤ 1,500자)

> 1,500자 초과 시 핵심만 남기고 세부는 `log.md`로 이관.
> 작업을 끝낸 봇이 갱신한다 (추가만, 삭제 금지).

## 현재 작업
Unity 프로젝트(6000.2.10f1 / Universal 2D) 생성·병합 완료. 첫 커밋 전.

**폴더 이름 주의**: 아트봇 산출물 폴더는 `assets/`가 아니라 **`art/`**다.
Unity가 루트에 `Assets/`를 강제하는데 Windows는 대소문자를 구분하지 않아 충돌한다.

## 직전 결정 / 가정
- 전송 계층: 기획=Slack(Hermes/gpt-5.5), 개발·아트=텔레그램, 산출물 확인=Slack 업로드
- 봇 간 소통은 `handoff/` 파일. 봇이 봇을 직접 호출하지 않음 (트리거=현우)
- 검수 2축: 코드=Codex, 기획·아트=Gemini

## 다음 단계
1. **새 세션을 `C:\Users\hyunw\Projects\unity-game` 에서 열 것** — `.mcp.json`이 프로젝트 스코프라 여기서 열어야 mcp-unity가 붙는다. 붙으면 에디터를 닫지 않고 `run_tests`로 게이트를 돌릴 수 있다.
2. `memory/Brief.md` 채우기 (기획봇 초안 → 현우 확정) — **지금 최대 병목.** 이게 비면 세 봇이 서로 다른 게임을 만든다.
3. 게이트 2(빌드) 배선: `Assets/Editor/BuildScript.cs`의 `BuildScript.PerformBuild`
4. spine-ai → Unity 어댑터 착수 (D-1 확정으로 착수 가능)

## 미해결 / 블로커
- **Unity 프로젝트 본체 없음** — 게이트 전부 미검증
- **Slack 왕복 실검증 미실시** — 현우가 Slack에서 기획봇에 말을 걸어 `docs/`에 파일이 떨어지는지 확인 필요
- Slack에 `#기획` `#아트` 채널 없음(현재 `office` 하나) — 현우가 생성 후 봇 초대

## 해소된 것 (2026-08-03)
- ~~Slack에 `file` 툴 없음~~ → **오판.** `platform_toolsets.slack: [hermes-slack]`은 별칭이고
  `resolve_toolset()`이 file/terminal/image_gen/vision 4종으로 확장한다 (`hermes tools --summary`로 확인).
- ~~Slack 업로드 유틸 30줄 필요~~ → **`hermes send`가 대체.** 게이트웨이 없이, LLM 없이 기존 봇
  토큰으로 전송. `MEDIA:<path>` 첨부 지원. **새 Slack 앱도 불필요.**
