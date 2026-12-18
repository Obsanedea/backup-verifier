# Five-minute reporting demo

This is synthetic data, not a customer scan. From the repository root on this development branch, save the following as demo-report.json:

```json
{"sourceFiles":4,"backupFiles":4,"differences":[{"path":"demo-missing.txt","status":"missing"},{"path":"demo-extra.txt","status":"extra"},{"path":"demo-changed.txt","status":"changed"}]}
```

Run `python summarize.py demo-report.json` with Python 3. Expected output (verified locally against blob 96689d11759f366f58bfda5532ce1b2f4f337c89 on 2026-12-18):

```text
Recorded scan: DIFFERENCES
Source files: 4
Backup files: 4
Matched: 2
Missing: 1
Extra: 1
Changed: 1
Not a restore test or independent verification.
```

Expected exit code: 1 (differences found, not a program failure). Equal file counts do not establish identical content. The summary omits filenames; review any output before sharing. This demo does not execute the PowerShell scanner or prove recoverability.

Evaluation question: Would a local, filename-free summary of file-copy discrepancies replace any manual reporting step in your workflow? Existing enterprise backup products already provide reporting; this demo is intended to evaluate a narrower local-file use case, not claim equivalent coverage.
