$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
foreach ($rel in @('scripts/perf-maintain.ps1', 'rollback.ps1')) {
    $path = Join-Path $root $rel
    $tokens = $null; $errors = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($path, [ref]$tokens, [ref]$errors)
    if ($errors -and $errors.Count -gt 0) {
        $errors | ForEach-Object { Write-Error "${rel}: $($_.Message) at line $($_.Extent.StartLineNumber)" }
        throw "PowerShell syntax errors in $rel"
    }
}
$xmlPath = Join-Path $root 'task-AutoMaintain.xml'
[xml](Get-Content -LiteralPath $xmlPath -Raw -Encoding UTF8) | Out-Null
foreach ($rel in @(
    'README.md', 'PROTECT-LIST.md', 'LICENSE', 'SECURITY.md', 'CONTRIBUTING.md', 'CHANGELOG.md', 'AGENTS.md',
    'docs/ARCHITECTURE.md', 'docs/TESTING.md', 'docs/FAQ.md', 'assets/icon.png', 'scripts/perf-maintain.ps1'
)) {
    if (-not (Test-Path (Join-Path $root $rel))) { throw "Missing required file: $rel" }
}
Write-Host 'win-perf verify: OK'
