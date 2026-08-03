# 완료 게이트 — 이 스크립트 통과만이 "완료"다 (CLAUDE.md 제4원칙).
#
# 사용: powershell -ExecutionPolicy Bypass -File tools\gate.ps1
#
# ⚠️ 미검증: Unity 프로젝트 본체가 아직 없어 1·2번 게이트는 실행된 적이 없다.
#    프로젝트 생성 후 최초 1회 수동 실행해서 통과를 확인할 것.

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$unity = 'C:\Program Files\Unity\Hub\Editor\6000.2.10f1\Editor\Unity.exe'
$out = Join-Path $PSScriptRoot 'results'
if (-not (Test-Path $out)) { New-Item -ItemType Directory $out | Out-Null }

$failed = @()

# --- 선행 확인: 에디터가 이 프로젝트를 잡고 있으면 배치모드가 Library 락에 걸린다 ---
# Unity가 뱉는 원본 에러가 알아보기 어려워서 여기서 먼저 명확히 잡는다.
$running = Get-CimInstance Win32_Process -Filter "Name='Unity.exe'" -ErrorAction SilentlyContinue |
           Where-Object { $_.CommandLine -match [regex]::Escape($repo) }
if ($running) {
    Write-Host "[FAIL] Unity 에디터가 이 프로젝트를 열고 있다 (PID $($running.ProcessId))."
    Write-Host "       배치모드 게이트는 Library 락 때문에 못 돈다. 둘 중 하나:"
    Write-Host "       - 에디터를 닫고 다시 실행"
    Write-Host "       - 또는 MCP의 run_tests 사용 (에디터가 열린 채로 동작, tools/setup-unity-mcp.ps1)"
    exit 1
}

# --- 게이트 1: Unity EditMode 테스트 ---
if (-not (Test-Path (Join-Path $repo 'Assets'))) {
    Write-Host '[SKIP] Unity 프로젝트 없음 (Assets/ 부재) — tools/README.md 참조'
} elseif (-not (Test-Path $unity)) {
    Write-Host "[SKIP] Unity 미발견: $unity"
} else {
    $xml = Join-Path $out 'editmode.testresults.xml'
    $log = Join-Path $out 'editmode.log'
    Write-Host '[RUN ] EditMode 테스트... (수 분 걸린다)'
    # Unity.exe는 GUI 서브시스템 실행 파일이라 `&` 연산자가 기다리지 않고 즉시 반환한다
    # ($LASTEXITCODE가 비어 게이트가 오판한다). Start-Process -Wait 로 반드시 대기시킬 것.
    $rc = (Start-Process -FilePath $unity -Wait -PassThru -NoNewWindow -ArgumentList @(
        '-runTests', '-batchmode', '-projectPath', $repo,
        '-testPlatform', 'EditMode', '-testResults', $xml, '-logFile', $log
    )).ExitCode
    if ($rc -ne 0) {
        $failed += "EditMode 테스트 (exit $rc) → $log"
    } elseif (-not (Test-Path $xml)) {
        # exit 0 인데 결과 XML이 없으면 테스트가 아예 안 돈 것이다 — 조용한 성공 차단.
        $failed += "EditMode 결과 XML 없음 — 테스트가 수집되지 않았다(asmdef 확인) → $log"
    } else {
        [xml]$r = Get-Content $xml
        $t = $r.'test-run'
        Write-Host "[PASS] EditMode — total=$($t.total) passed=$($t.passed) failed=$($t.failed) skipped=$($t.skipped)"
        if ([int]$t.total -eq 0) { $failed += "EditMode 테스트가 0개 — 게이트가 아무것도 검증하지 않았다" }
    }
}

# --- 게이트 2: 빌드 ---
# Assets/Editor/BuildScript.cs 의 BuildScript.PerformBuild 가 필요하다 (아직 없음).
$buildScript = Join-Path $repo 'Assets\Editor\BuildScript.cs'
if (-not (Test-Path $buildScript)) {
    Write-Host '[SKIP] 빌드 게이트 — Assets/Editor/BuildScript.cs 미작성'
} else {
    $log = Join-Path $out 'build.log'
    Write-Host '[RUN ] 빌드...'
    & $unity -batchmode -quit -projectPath $repo `
        -executeMethod BuildScript.PerformBuild -logFile $log
    if ($LASTEXITCODE -ne 0) { $failed += "빌드 (exit $LASTEXITCODE) → $log" }
    else { Write-Host '[PASS] 빌드' }
}

# --- 게이트 3: Spine 에셋 검증 ---
$spineDir = Join-Path $repo 'art\spine'
$skeletons = @()
if (Test-Path $spineDir) { $skeletons = Get-ChildItem $spineDir -Filter '*.json' -Recurse }
if ($skeletons.Count -eq 0) {
    Write-Host '[SKIP] Spine 에셋 없음'
} else {
    foreach ($s in $skeletons) {
        Write-Host "[RUN ] spine-ai validate $($s.Name)"
        $res = & spine-ai validate $s.FullName 2>&1
        $res | Out-File (Join-Path $out "validate-$($s.BaseName).log") -Encoding utf8
        # 본 유실 경고가 있으면 exit 0 이어도 실패로 본다 (CLAUDE.md 게이트 규정).
        if ($LASTEXITCODE -ne 0 -or ($res -match '경고|warning|missing')) {
            $failed += "spine validate: $($s.Name)"
        } else { Write-Host "[PASS] $($s.Name)" }
    }
}

# --- 결과 ---
if ($failed.Count -gt 0) {
    Write-Host ''
    Write-Host '=== GATE FAILED ==='
    $failed | ForEach-Object { Write-Host "  - $_" }
    exit 1
}
Write-Host ''
Write-Host '=== GATE PASSED ==='
exit 0
