#!/usr/bin/env python3
"""MVP 스펙이 서식(docs/_TEMPLATE-mvp-spec.md)을 지키는지 검사한다.

왜 스크립트인가: 길이 제약을 검수 모델에게 물으면 매번 판정이 흔들린다.
기계적으로 셀 수 있는 것은 기계가 센다 — 오늘 만든 다른 게이트들과 같은 원리.

사용: python tools/check_spec_form.py docs/MVP-<이름>.md
반환: 0=통과 / 1=위반
"""
import re
import sys
from pathlib import Path

# Windows 콘솔 기본값(cp949)에서 한글이 깨진다. 워커가 stdout을 읽어야 하므로 강제.
if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")

# (번호, 이름, 줄 상한, 필수 여부) — _TEMPLATE-mvp-spec.md 의 예산표와 일치해야 한다.
FORM = [
    (1, "한 줄 정의", 2, True),
    (2, "데이터 근거", 6, True),
    (3, "데이터 규격", 10, True),
    (4, "세션 템포", 4, True),
    (5, "핵심 상호작용 구현 방식", 8, True),
    (6, "감각 피드백 명세", 8, False),
    (7, "포함 범위 (기능·화면·입력)", 10, True),
    (8, "제외 범위", 10, True),
    (9, "완료 조건", 12, True),
    (10, "병목 Risk", 6, True),
]
TOTAL_CAP = sum(n for _, _, n, _ in FORM)

# 근거 없는 수치를 확정 스펙처럼 쓰는 것을 막는다.
NUM_RE = re.compile(r"\d+\s*(?:%|초|분|개|종|키)")
MARK_RE = re.compile(r"초기값|\[실측\]")


def sections(text):
    """'## <번호>. <이름>' 기준으로 쪼갠다. 번호로 매칭해 이름 변경에 강하게."""
    out = {}
    cur = None
    for line in text.splitlines():
        m = re.match(r"^##\s*(\d+)\.", line)
        if m:
            cur = int(m.group(1))
            out[cur] = []
        elif cur is not None:
            out[cur].append(line)
    return out


def main():
    if len(sys.argv) != 2:
        print("사용: python tools/check_spec_form.py <스펙파일>")
        return 2
    path = Path(sys.argv[1])
    if not path.is_file():
        print(f"파일 없음: {path}")
        return 2

    text = path.read_text(encoding="utf-8")
    found = sections(text)
    problems = []
    total = 0

    for num, name, cap, required in FORM:
        body = found.get(num)
        if body is None:
            if required:
                problems.append(f"[누락] {num}. {name}")
            continue
        lines = [ln for ln in body if ln.strip()]
        total += len(lines)
        if len(lines) > cap:
            problems.append(f"[초과] {num}. {name}: {len(lines)}줄 / 상한 {cap}")
        if required and not lines:
            problems.append(f"[비어있음] {num}. {name}")

    if total > TOTAL_CAP:
        problems.append(f"[총량 초과] {total}줄 / 상한 {TOTAL_CAP}")

    # 표기 규약: 수치를 쓰는 줄에 초기값/[실측] 표기가 하나도 없으면 경고.
    numeric = [ln for body in found.values() for ln in body if NUM_RE.search(ln)]
    if numeric and not any(MARK_RE.search(ln) for ln in numeric):
        problems.append("[표기] 수치가 있는데 `초기값` / `[실측]` 표기가 전혀 없다")

    print(f"{path.name}: {total}줄 / 상한 {TOTAL_CAP}")
    if problems:
        print("=== FORM 위반 ===")
        for p in problems:
            print("  -", p)
        return 1
    print("=== FORM OK ===")
    return 0


if __name__ == "__main__":
    sys.exit(main())
