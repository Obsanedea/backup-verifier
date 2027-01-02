import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).with_name('summarize.py')

class SummaryCLI(unittest.TestCase):
    def run_report(self, payload):
        with tempfile.TemporaryDirectory() as folder:
            report = Path(folder) / 'report.json'
            report.write_bytes(payload)
            return subprocess.run([sys.executable, str(SCRIPT), str(report)], capture_output=True, text=True)

    def test_match_bom(self):
        result = self.run_report(json.dumps(dict(sourceFiles=2, backupFiles=2, differences=[])).encode('utf-8-sig'))
        self.assertEqual(result.returncode, 0)
        self.assertIn('Matched: 2', result.stdout)

    def test_difference_privacy(self):
        result = self.run_report(json.dumps(dict(sourceFiles=2, backupFiles=1, differences=[dict(path='private.txt', status='missing')])).encode())
        self.assertEqual(result.returncode, 1)
        self.assertIn('Missing: 1', result.stdout)
        self.assertNotIn('private.txt', result.stdout + result.stderr)

    def test_invalid_json(self):
        result = self.run_report(b'{private')
        self.assertEqual(result.returncode, 2)
        self.assertNotIn('private', result.stdout + result.stderr)

    def test_inconsistent_counts(self):
        result = self.run_report(b'{"sourceFiles":2,"backupFiles":1,"differences":[]}')
        self.assertEqual(result.returncode, 2)

    def test_missing_argument(self):
        result = subprocess.run([sys.executable, str(SCRIPT)], capture_output=True, text=True)
        self.assertEqual(result.returncode, 2)

if __name__ == '__main__':
    unittest.main()
