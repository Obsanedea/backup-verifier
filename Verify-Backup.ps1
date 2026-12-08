[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Source,
    [Parameter(Mandatory)][string]$Backup
)

$ErrorActionPreference = 'Stop'

function Get-Inventory([string]$Path) {
    $root = Get-Item -LiteralPath $Path -Force
    if (-not $root.PSIsContainer -or $root.PSProvider.Name -ne 'FileSystem') {
        throw "Expected a filesystem directory: $Path"
    }

    $files = [System.Collections.Generic.Dictionary[string, string]]::new([StringComparer]::Ordinal)
    $pending = [System.Collections.Generic.Stack[object]]::new()
    $pending.Push(@{ Item = $root; Relative = '' })
    while ($pending.Count) {
        $entry = $pending.Pop()
        $item = $entry.Item
        if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
            throw "Cannot verify a symbolic link or reparse point: $($item.FullName)"
        }

        if ($item.PSIsContainer) {
            foreach ($child in Get-ChildItem -LiteralPath $item.FullName -Force) {
                $relative = if ($entry.Relative) { "$($entry.Relative)/$($child.Name)" } else { $child.Name }
                $pending.Push(@{ Item = $child; Relative = $relative })
            }
        } else {
            $files.Add($entry.Relative, (Get-FileHash -LiteralPath $item.FullName -Algorithm SHA256).Hash)
        }
    }
    return ,$files
}

try {
    $sourceFiles = Get-Inventory $Source
    $backupFiles = Get-Inventory $Backup
    $paths = [System.Collections.Generic.SortedSet[string]]::new([StringComparer]::Ordinal)
    $paths.UnionWith($sourceFiles.Keys)
    $paths.UnionWith($backupFiles.Keys)
    $differences = @(foreach ($path in $paths) {
        if (-not $backupFiles.ContainsKey($path)) {
            @{ path = $path; status = 'missing' }
        } elseif (-not $sourceFiles.ContainsKey($path)) {
            @{ path = $path; status = 'extra' }
        } elseif ($sourceFiles[$path] -ne $backupFiles[$path]) {
            @{ path = $path; status = 'changed' }
        }
    })
    @{
        sourceFiles = $sourceFiles.Count
        backupFiles = $backupFiles.Count
        differences = $differences
    } | ConvertTo-Json -Depth 4
    if ($differences.Count) { exit 1 }
    exit 0
} catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    exit 2
}
