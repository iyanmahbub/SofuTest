import hashlib
import json
import os
from pathlib import Path
import plistlib
import subprocess
import sys
import zipfile


def ipa_summary(path):
    with zipfile.ZipFile(path) as archive:
        names = [n for n in archive.namelist() if n.startswith('Payload/') and n.count('/') == 2 and n.endswith('.app/Info.plist')]
        if len(names) != 1:
            raise ValueError('Expected one main application plist')
        info = plistlib.loads(archive.read(names[0]))
    with path.open('rb') as source:
        checksum = hashlib.sha256()
        for chunk in iter(lambda: source.read(1024 * 1024), b''):
            checksum.update(chunk)
        digest = checksum.hexdigest()
    return f"## Device IPA\n\n| Size (MB) | Version | Build | SHA-256 |\n| ---: | --- | --- | --- |\n| {path.stat().st_size / 1_000_000:.2f} | {info['CFBundleShortVersionString']} | {info['CFBundleVersion']} | `{digest}` |\n\nUnsigned; a valid signing identity is required for installation.\n"


def tests_summary(root):
    rows = []
    failures = 0
    counts = dict(total=0, passed=0, failed=0, skipped=0, runs=0)
    for result in sorted(root.glob('*.xcresult')):
        data = subprocess.check_output(['xcrun', 'xcresulttool', 'get', 'test-results', 'summary', '--path', str(result)], text=True)
        summary = json.loads(data)
        (root / (result.stem + '.json')).write_text(json.dumps(summary, indent=2))
        total, failed = summary.get('totalTestCount', 0), summary.get('failedTests', 0)
        if int(total) <= 0:
            raise ValueError('Test run contains no tests: ' + result.stem)
        failures += int(failed)
        counts['total'] += int(total)
        counts['passed'] += int(summary.get('passedTests', 0))
        counts['failed'] += int(failed)
        counts['skipped'] += int(summary.get('skippedTests', 0))
        counts['runs'] += 1
        rows.append(f"| {result.stem} | {total} | {summary.get('passedTests', 0)} | {failed} | {summary.get('skippedTests', 0)} |")
    root.mkdir(parents=True, exist_ok=True)
    (root / 'test-counts.json').write_text(json.dumps(counts, indent=2) + '\n')
    if not rows:
        raise ValueError('No test results were produced')
    text = '## Simulator QA\n\n| Run | Total | Passed | Failed | Skipped |\n| --- | ---: | ---: | ---: | ---: |\n' + '\n'.join(rows) + '\n'
    return text, failures


if __name__ == '__main__':
    mode, path = sys.argv[1], Path(sys.argv[2])
    text, failures = (ipa_summary(path), 0) if mode == 'ipa' else tests_summary(path)
    with Path(os.environ['GITHUB_STEP_SUMMARY']).open('a') as output:
        output.write(text)
    if failures:
        raise SystemExit('Native tests failed')
