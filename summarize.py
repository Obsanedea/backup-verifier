"""Render a Backup Verifier JSON report as a filename-free text summary.

Usage: python summarize.py report.json
Exit 0: matching files; 1: differences; 2: invalid or unreadable report.
This summarizes an existing scan, not a new verification or restore test.
"""
import json
import sys
from collections import Counter

def summarize(report):
    if not isinstance(report, dict):
        raise ValueError("Expected report object")
    source, backup = report.get("sourceFiles"), report.get("backupFiles")
    differences = report.get("differences")
    if any(type(n) is not int or n < 0 for n in (source, backup)) or not isinstance(differences, list):
        raise ValueError("Invalid report fields")
    counts = Counter()
    seen = set()
    for entry in differences:
        if not isinstance(entry, dict):
            raise ValueError("Invalid difference")
        path, status = entry.get("path"), entry.get("status")
        if not isinstance(path, str) or not path or path in seen or status not in ("missing", "extra", "changed"):
            raise ValueError("Invalid or duplicate difference")
        seen.add(path)
        counts[status] += 1
    matched = source - counts["missing"] - counts["changed"]
    if matched < 0 or matched != backup - counts["extra"] - counts["changed"]:
        raise ValueError("Inconsistent file counts")
    result = "DIFFERENCES" if differences else "MATCH"
    return (f"Recorded scan: {result}\nSource files: {source}\nBackup files: {backup}\n"
            f"Matched: {matched}\nMissing: {counts['missing']}\nExtra: {counts['extra']}\n"
            f"Changed: {counts['changed']}\nNot a restore test or independent verification."), int(bool(differences))

def reject_duplicate_keys(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError("Duplicate JSON key")
        result[key] = value
    return result

def main():
    if len(sys.argv) != 2:
        print("Usage: python summarize.py report.json", file=sys.stderr)
        return 2
    try:
        with open(sys.argv[1], encoding="utf-8-sig") as handle:
            message, code = summarize(json.load(handle, object_pairs_hook=reject_duplicate_keys))
    except (OSError, ValueError, UnicodeError):
        print("Invalid or unreadable report", file=sys.stderr)
        return 2
    print(message)
    return code

if __name__ == "__main__":
    sys.exit(main())
