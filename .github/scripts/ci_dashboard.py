import json
import os
from pathlib import Path

from ci_summary import ipa_summary


def dashboard(stages, packages, artifacts):
    rows = ['## Build dashboard', '', '| Stage | Result |', '| --- | --- |']
    rows += [f'| {name} | {stage["result"]} |' for name, stage in stages.items()]
    available = any(a['name'] == 'ui-screenshots' and not a.get('expired', False) for a in artifacts)
    rows += [f'| Visual artifacts | {"Available" if available else "Not produced"} |', '']
    for package in sorted(packages.glob('*.ipa')):
        rows.append(ipa_summary(package))
    if stages['device-ipa']['result'] == 'success' and not list(packages.glob('*.ipa')):
        raise ValueError('Device build succeeded without its IPA')
    if stages['simulator-qa']['result'] == 'success' and not available:
        raise ValueError('Simulator QA succeeded without visual artifacts')
    counts = Path('test-summary/test-counts.json')
    if counts.exists():
        tests = json.loads(counts.read_text())
        rows += ['## Test executions', '', '| Runs | Total | Passed | Failed | Skipped |', '| ---: | ---: | ---: | ---: | ---: |',
                 f"| {tests['runs']} | {tests['total']} | {tests['passed']} | {tests['failed']} | {tests['skipped']} |", '']
    else:
        rows += ['Test counts: not available for this run.', '']
    return '\n'.join(rows) + '\n'


if __name__ == '__main__':
    pages = json.loads(Path('artifacts.json').read_text())
    artifacts = [artifact for page in pages for artifact in page['artifacts']]
    text = dashboard(json.loads(os.environ['STAGES']), Path('packages'), artifacts)
    with open(os.environ['GITHUB_STEP_SUMMARY'], 'a') as summary:
        summary.write(text)
