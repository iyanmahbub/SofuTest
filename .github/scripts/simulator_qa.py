import concurrent.futures
import json
import os
from pathlib import Path
import plistlib
import signal
import subprocess
import time


def run(*args, **kwargs):
    return subprocess.run(args, check=True, text=True, **kwargs)


def choose_devices(data):
    runtimes = sorted((r for r in data['devices'] if '.iOS-' in r),
                      key=lambda r: tuple(int(n) for n in r.split('.iOS-')[-1].split('-')), reverse=True)
    for runtime in runtimes:
        phones = [d for d in data['devices'][runtime] if d.get('isAvailable') and d['name'].startswith('iPhone')]
        compact = [d for d in phones if 'mini' in d['name'] or 'SE' in d['name'] or d['name'].endswith('e')]
        standard = [d for d in phones if not any(token in d['name'] for token in ['Max', 'Plus', 'mini', 'SE']) and not d['name'].endswith('e')]
        if compact and standard:
            compact.sort(key=lambda d: (0 if 'SE' in d['name'] else 1 if 'mini' in d['name'] else 2, d['name']))
            standard.sort(key=lambda d: ('Pro' not in d['name'], d['name']))
            return [compact[0], standard[0]]
    raise RuntimeError('Compact and standard iPhone simulators are required')


def test_command(plan, udid, result):
    return ['xcodebuild', '-xctestrun', str(plan), '-destination', f'platform=iOS Simulator,id={udid}',
            '-resultBundlePath', str(result), '-parallel-testing-enabled', 'NO', '-test-timeouts-enabled', 'YES',
            '-default-test-execution-time-allowance', '360', '-maximum-test-execution-time-allowance', '420',
            'CODE_SIGNING_ALLOWED=NO', 'test-without-building']


def record_walkthrough(plan, udid, root):
    movie = root / 'walkthrough.mov'
    recorder = subprocess.Popen(['xcrun', 'simctl', 'io', udid, 'recordVideo', '--codec=h264', str(movie)])
    try:
        with open('test-walkthrough.log', 'w') as log:
            run(*test_command(plan, udid, root / 'walkthrough.xcresult'),
                '-only-testing:RyukSignUITests/NavigationSmokeTests/testVisualWalkthrough', stdout=log, stderr=subprocess.STDOUT)
    finally:
        if recorder.poll() is None:
            recorder.send_signal(signal.SIGINT)
        try:
            recorder.wait(timeout=20)
        except subprocess.TimeoutExpired:
            recorder.kill()
            recorder.wait()
    duration = float(subprocess.check_output(['ffprobe', '-v', 'error', '-show_entries', 'format=duration',
                                             '-of', 'default=noprint_wrappers=1:nokey=1', str(movie)], text=True))
    if duration <= 0:
        raise ValueError('Walkthrough recording is empty')
    target = root / 'screenshots/ui-walkthrough.gif'
    run('ffmpeg', '-y', '-loglevel', 'error', '-i', str(movie), '-filter_complex',
        f'[0:v]setpts=6*(PTS-STARTPTS)/{duration},fps=10,scale=320:-1:flags=lanczos,split[a][b];'
        '[a]palettegen=max_colors=96[p];[b][p]paletteuse=dither=bayer', '-t', '6', '-loop', '0', str(target))


def snapshot(udid, appearance, root):
    products = Path(os.environ['RUNNER_TEMP']) / 'DerivedData/Build/Products/Debug-iphonesimulator'
    app = products / 'RyukSign.app'
    bundle = plistlib.loads((app / 'Info.plist').read_bytes())['CFBundleIdentifier']
    run('xcrun', 'simctl', 'install', udid, str(app))
    run('xcrun', 'simctl', 'launch', '--terminate-running-process', udid, bundle,
        '-AppleLanguages', '(en)', '-AppleLocale', 'en_US', '-SofuTest.defaultLaunchTab', 'home',
        '-SofuTest.appLockEnabled', 'NO', '-Feather.userInterfaceStyle', '0',
        '-Feather.selfUpdateAutoCheck', 'NO', '-RyukSign.checkUpdatesOnLaunch', 'NO')
    time.sleep(2)
    run('xcrun', 'simctl', 'io', udid, 'screenshot', str(root / 'screenshots' / f'{appearance}.png'))


def test_phone(device, root, gallery=False):
    udid = device['udid']
    if device['state'] != 'Booted':
        run('xcrun', 'simctl', 'boot', udid)
    run('xcrun', 'simctl', 'bootstatus', udid, '-b')
    plans = list((Path(os.environ['RUNNER_TEMP']) / 'DerivedData/Build/Products').glob('*.xctestrun'))
    if len(plans) != 1:
        raise RuntimeError('Expected one compiled test plan')
    failures = []
    try:
        for appearance in ['light', 'dark']:
            name = device['name'].replace(' ', '-') + '-' + appearance
            print(f'::group::{name}', flush=True)
            run('xcrun', 'simctl', 'ui', udid, 'appearance', appearance)
            result = root / (name + '.xcresult')
            with open('test-' + name + '.log', 'w') as log:
                status = subprocess.run(test_command(plans[0], udid, result) +
                                        ['-skip-testing:RyukSignUITests/NavigationSmokeTests/testVisualWalkthrough'],
                                        stdout=log, stderr=subprocess.STDOUT).returncode
            screenshots = root / 'screenshots' / name
            screenshots.mkdir(parents=True, exist_ok=True)
            if result.exists():
                summary = json.loads(subprocess.check_output(['xcrun', 'xcresulttool', 'get', 'test-results', 'summary', '--path', str(result)], text=True))
                for failure in summary.get('testFailures', []):
                    message = name + ': ' + failure.get('testName', '') + ': ' + failure.get('failureText', '')
                    print('::error::' + message.replace('%', '%25').replace('\n', '%0A'), flush=True)
                run('xcrun', 'xcresulttool', 'export', 'attachments', '--path', str(result), '--output-path', str(screenshots))
            if status:
                failures.append(name)
            elif gallery:
                snapshot(udid, appearance, root)
                if appearance == 'light':
                    record_walkthrough(plans[0], udid, root)
            print('::endgroup::', flush=True)
    finally:
        run('xcrun', 'simctl', 'shutdown', udid)
    return failures


if __name__ == '__main__':
    data = json.loads(subprocess.check_output(['xcrun', 'simctl', 'list', 'devices', 'available', '--json'], text=True))
    devices = choose_devices(data)
    root = Path(os.environ['RUNNER_TEMP']) / 'qa-results'
    (root / 'screenshots').mkdir(parents=True, exist_ok=True)
    # Shared hosted macOS runners can starve SpringBoard/background assertions
    # when two full XCTest UI sessions run together. Preserve every phone and
    # appearance, but give each session exclusive simulator execution resources.
    results = [test_phone(device, root, index == 1) for index, device in enumerate(devices)]
    failures = [name for result in results for name in result]
    if failures:
        raise SystemExit('Failed: ' + ', '.join(failures))
