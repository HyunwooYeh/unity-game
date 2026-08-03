# Unity MCP 연결 설정 — 개발봇이 실행 중인 Unity 에디터에 직접 붙게 한다.
#
# 왜 필요한가: 배치모드 게이트는 1회에 수십 초~분이 든다. MCP는 살아 있는 에디터에
# 붙어 씬 하이어라키·컴포넌트·콘솔을 읽고 테스트를 돌린다(초 단위).
#
# 선행 조건 (현우가 Unity에서 1회):
#   Window > Package Manager > + > Add package from git URL
#   https://github.com/CoderGamester/mcp-unity.git
#   설치 후: Tools > MCP Unity > Server Window > Start Server
#
# 그다음 이 스크립트를 돌리면 .mcp.json 을 자동으로 써준다.
# 패키지를 업데이트해 PackageCache 해시가 바뀌면 다시 돌리면 된다.

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot

# ── 1. Node 확인 (mcp-unity 요구: Node 18+, npm 9+) ──
try {
    $nodeVer = (& node --version) -replace '^v', ''
    $major = [int]($nodeVer -split '\.')[0]
    if ($major -lt 18) { throw "Node $nodeVer — 18 이상 필요" }
    Write-Host "[OK  ] Node $nodeVer"
} catch {
    Write-Host "[FAIL] Node 확인 실패: $_"
    exit 1
}

# ── 2. PackageCache에서 mcp-unity 찾기 (해시는 패키지 버전마다 다름) ──
$cache = Join-Path $repo 'Library\PackageCache'
if (-not (Test-Path $cache)) {
    Write-Host "[FAIL] Library/PackageCache 없음 — Unity를 한 번 열어야 한다."
    exit 1
}
$pkg = Get-ChildItem $cache -Directory -Filter 'com.gamelovers.mcp-unity@*' |
       Sort-Object LastWriteTime -Descending | Select-Object -First 1
if ($null -eq $pkg) {
    Write-Host "[FAIL] mcp-unity 패키지 미설치."
    Write-Host "       Unity > Window > Package Manager > + > Add package from git URL"
    Write-Host "       https://github.com/CoderGamester/mcp-unity.git"
    exit 1
}

$entry = Join-Path $pkg.FullName 'Server~\build\index.js'
if (-not (Test-Path $entry)) {
    Write-Host "[FAIL] 서버 진입점 없음: $entry"
    Write-Host "       패키지는 깔렸지만 Server~ 빌드가 없다. 패키지 문서의 서버 빌드 단계 확인."
    exit 1
}
Write-Host "[OK  ] mcp-unity: $($pkg.Name)"

# ── 3. .mcp.json 작성 (기존 서버 항목은 보존) ──
$mcpPath = Join-Path $repo '.mcp.json'
if (Test-Path $mcpPath) {
    $cfg = Get-Content $mcpPath -Raw | ConvertFrom-Json
    Write-Host "[INFO] 기존 .mcp.json 갱신"
} else {
    $cfg = [pscustomobject]@{ mcpServers = [pscustomobject]@{} }
}
if ($null -eq $cfg.mcpServers) {
    $cfg | Add-Member -NotePropertyName mcpServers -NotePropertyValue ([pscustomobject]@{}) -Force
}

# 경로는 리포 기준 상대경로로 — 절대경로를 박으면 공개 리포에 로컬 경로가 남는다.
$relative = $entry.Substring($repo.Length).TrimStart('\') -replace '\\', '/'
$server = [pscustomobject]@{ command = 'node'; args = @($relative) }
$cfg.mcpServers | Add-Member -NotePropertyName 'mcp-unity' -NotePropertyValue $server -Force

$cfg | ConvertTo-Json -Depth 10 | Out-File $mcpPath -Encoding utf8
Write-Host "[OK  ] .mcp.json 작성: $relative"
Write-Host ""
Write-Host "다음: Unity에서 Tools > MCP Unity > Server Window > Start Server"
Write-Host "     그리고 Claude Code 세션을 재시작하면 mcp-unity 툴이 붙는다."
