"""Shared release identities and local package integrity checks (standard library)."""
import hashlib
import plistlib
import re
import zipfile
from pathlib import Path

BASE = 'ryuk2.anoxclan.com'
CHANNELS = {
    'stable': ('SofuTest', '', 'SofuTest.ipa'),
    'nightly': ('SofuTest Nightly', '.nightly', 'SofuTest-Nightly.ipa'),
    'dev': ('SofuTest Dev', '.dev', 'SofuTest-Dev.ipa'),
    'beta': ('SofuTest Beta', '.beta', 'SofuTest-Beta.ipa'),
}


def identity(channel):
    name, suffix, filename = CHANNELS[channel]
    return dict(channel=channel, display_name=name, bundle_id=BASE+suffix,
                widget_id=BASE+suffix+'.FeatherWidgetExtension', scheme='sofutest'+suffix.replace('.', '-'),
                app_group='group.'+BASE+suffix, filename=filename)


def package_info(path, channel=None):
    path = Path(path)
    with zipfile.ZipFile(path) as archive:
        if archive.testzip():
            raise ValueError('Damaged ZIP member')
        infos = [n for n in archive.namelist() if re.fullmatch(r'Payload/[^/]+\.app/Info.plist', n)]
        if len(infos) != 1:
            raise ValueError('Expected exactly one main application')
        info = plistlib.loads(archive.read(infos[0]))
        if channel and info.get('CFBundleIdentifier') != identity(channel)['bundle_id']:
            raise ValueError('Package channel identity mismatch')
        version = str(info.get('CFBundleShortVersionString', ''))
        if not re.fullmatch(r'\d+(?:\.\d+){0,2}', version):
            raise ValueError('Package lacks a numeric marketing version')
    digest = hashlib.sha256()
    with path.open('rb') as stream:
        for block in iter(lambda: stream.read(1024*1024), b''):
            digest.update(block)
    return dict(filename=path.name, size=path.stat().st_size, sha256=digest.hexdigest(),
                version=version, buildVersion=str(info.get('CFBundleVersion', '')), bundleIdentifier=info['CFBundleIdentifier'])
