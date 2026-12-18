$ErrorActionPreference = 'Stop'
$script = Join-Path (Split-Path $PSScriptRoot -Parent) 'Verify-Backup.ps1'
$exe = (Get-Process -Id $PID).Path
$root = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
$s = Join-Path $root 'source'
$b = Join-Path $root 'backup'
function Check($expected, $statuses) {
    $output = & $exe -NoProfile -File $script -Source $s -Backup $b
    $code = $LASTEXITCODE
    if ($code -ne $expected) { throw "Expected exit $expected, got $code" }
    $report = ($output -join "`n") | ConvertFrom-Json
    $actual = @($report.differences | ForEach-Object { "$($_.path):$($_.status)" } | Sort-Object)
    if (($actual -join ',') -ne ($statuses -join ',')) { throw "Unexpected differences: $actual" }
}
try {
    New-Item -ItemType Directory -Path $s,$b | Out-Null
    Check 0 @()
    [IO.File]::WriteAllText((Join-Path $s 'same.txt'), 'abc')
    [IO.File]::WriteAllText((Join-Path $b 'same.txt'), 'abc')
    Check 0 @()
    [IO.File]::WriteAllText((Join-Path $b 'same.txt'), 'xyz')
    [IO.File]::WriteAllText((Join-Path $s 'missing.txt'), 'a')
    [IO.File]::WriteAllText((Join-Path $b 'extra.txt'), 'b')
    Check 1 @('extra.txt:extra','missing.txt:missing','same.txt:changed')
    Write-Output 'PASS: empty, identical, and mixed differences'
} finally {
    if (Test-Path -LiteralPath $root) { Remove-Item -LiteralPath $root -Recurse -Force }
}
