# Verification runbook

Use a stable source and backup (or snapshots). Run the verifier on synthetic files first. Do not run against actively changing trees. Keep reports local because relative filenames may be sensitive.

```powershell
powershell -NoProfile -File .\Verify-Backup.ps1 -Source 'D:\Source' -Backup 'E:\Backup' > report.json
$verificationExit = $LASTEXITCODE
```

Record the date, scope, verifier revision and exit code separately. Exit 0 means matching regular file paths and contents within the scan scope; exit 1 means differences; exit 2 means a failed scan, not a successful verification. Never treat an empty or malformed report as a pass. Investigate differences without automatically deleting or overwriting files.

A matching report does not prove application recovery, metadata preservation, ransomware resistance or backup retention. Perform a separate restore exercise and verify that restored applications and files are usable.

## Acceptance checks for the test branch

Run `powershell -NoProfile -File tests/Smoke.ps1` from the repository root. Expect a zero process exit code and the PASS message. The suite covers empty trees, identical content and mixed missing/extra/changed files. Record actual output before merging; written tests alone are not evidence of a passing run.
