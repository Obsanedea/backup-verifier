# Backup Verifier

Check whether a file backup contains the same bytes as its source. Use it after copying a photo archive, migrating to a new drive, or restoring a backup. It reads both directory trees and writes a JSON report to standard output.

## Run it

On Windows with PowerShell 5.1 or newer:

```powershell
powershell -NoProfile -File .\Verify-Backup.ps1 -Source 'D:\Photos' -Backup 'E:\Photos'
```

The report includes file counts for each side and an array of differences. Paths are relative to the directory you passed. Each file is compared using SHA-256, so changes can be detected even when file sizes and timestamps match.

| Difference | Meaning |
| --- | --- |
| missing | The file exists only in the source. |
| extra | The file exists only in the backup. |
| changed | The file exists at the same path on both sides, with different content. |

Exit code 0 means every file matches. Exit code 1 means differences were found. Exit code 2 means the scan failed and the error is on standard error.

## Scope

Run against directories that are no longer being written to, or against filesystem snapshots. A scan reads both trees sequentially and cannot guarantee a consistent result while files are changing. Path matching is case-sensitive. Hidden files are included. The scan stops if it encounters a symbolic link or another filesystem reparse point. It compares regular file contents and paths. Empty directories, timestamps, permissions, alternate data streams, and other metadata are outside its scope.
