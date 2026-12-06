import concurrent.futures
import json
import os
from pathlib import Path
import subprocess


def run(*args, **kwargs):
    return subprocess.run(args, check=True, text=True, **kwargs)


def choose_devices(data):
    runtimes = sorted((r for r in data['devices'] if '.iOS-' in r), reverse=True)
    for runtime in runtimes:
        phones = [d for d in data['devices'][runtime] if d.get('isAvailable') and d['name'].startswith('iPhone')]
        compact = [d for d in phones if 'mini' in d['name'] or 'SE' in d['name'] or d['name'].endswith('e')]
        standard = [d for d in phones if not any(token in d['name'] for token in ['Max', 'Plus', 'mini', 'SE']) and not d['name'].endswith('e')]
        if compact and standard:
            compact.sort(key=lambda d: (0 if 'SE' in d['name'] else 1 if 'mini' in d['name'] else 2, d['name']))
            return [compact[0], standard[0]]
    raise RuntimeError('Compact and standard iPhone simulators are required')


def test_phone(device, root):
    udid = device['udid']
    run('xcrun', 'simctl', 'boot', udid) if device['state'] != 'Booted' else None
    run('xcrun', 'simctl', 'bootstatus', udid, '-b')
    failures = []
    try:
        for appearance in ['light', 'dark']:
            name = device['name'].replace(' ', '-') + '-' + appearance
            run('xcrun', 'simctl', 'ui', udid, 'appearance', appearance)
            result = root / (name + '.xcresult')
            plans = list((Path(os.environ['RUNNER_TEMP']) / 'DerivedData/Build/Products').glob('*.xctestrun'))
            if len(plans) != 1:
                raise RuntimeError('Expected one compiled test plan')
            command = ['xcodebuild', '-xctestrun', str(plans[0]), '-destination', f'platform=iOS Simulator,id={udid}',
                       '-resultBundlePath', str(result), '-parallel-testing-enabled', 'NO', '-test-timeouts-enabled', 'YES',
                       '-default-test-execution-time-allowance', '120',
                       '-maximum-test-execution-time-allowance', '180', 'CODE_SIGNING_ALLOWED=NO', 'test-without-building']
            with open('test-' + name + '.log', 'w') as log:
                status = subprocess.run(command, stdout=log, stderr=subprocess.STDOUT).returncode
            screenshots = root / 'screenshots' / name
            screenshots.mkdir(parents=True, exist_ok=True)
            if result.exists():
                run('xcrun', 'xcresulttool', 'export', 'attachments', '--path', str(result), '--output-path', str(screenshots))
            if status:
                failures.append(name)
    finally:
        run('xcrun', 'simctl', 'shutdown', udid)
    return failures


if __name__ == '__main__':
    data = json.loads(subprocess.check_output(['xcrun', 'simctl', 'list', 'devices', 'available', '--json'], text=True))
    devices = choose_devices(data)
    root = Path(os.environ['RUNNER_TEMP']) / 'qa-results'
    root.mkdir(parents=True, exist_ok=True)
    with concurrent.futures.ThreadPoolExecutor(max_workers=2) as pool:
        results = list(pool.map(lambda device: test_phone(device, root), devices))
    failures = [name for result in results for name in result]
    if failures:
        raise SystemExit('Failed: ' + ', '.join(failures))
