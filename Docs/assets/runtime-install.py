"""Install the pinned local store in a-Shell Documents, without handling credentials."""
import hashlib
import io
import json
import os
from pathlib import Path
import re
import shutil
import tarfile
import tempfile
import urllib.request

BASE = 'https://iyanmahbub.github.io/SofuTest/'


def fetch(relative, limit):
    with urllib.request.urlopen(BASE + relative, timeout=60) as response:
        data = response.read(limit + 1)
    if len(data) > limit:
        raise ValueError('Download exceeds its size limit.')
    return data


def main():
    os.umask(0o077)
    config = json.loads(fetch('site-config.json', 16384))
    command = config['runtimeCommand']
    if not re.fullmatch(r'[a-z][a-z0-9_]{1,30}', command):
        raise ValueError('Invalid runtime command.')
    archive = fetch('assets/store-runtime.tar.gz', 16 * 1024 * 1024)
    expected = fetch('assets/store-runtime.sha256', 256).decode().strip()
    if hashlib.sha256(archive).hexdigest() != expected:
        raise ValueError('Runtime checksum does not match. Try again.')
    docs = Path.home()/'Documents'; docs.mkdir(exist_ok=True)
    home = docs/('.'+command); home.mkdir(mode=0o700, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=home) as work:
        stage = Path(work)/'app'; stage.mkdir()
        with tarfile.open(fileobj=io.BytesIO(archive), mode='r:gz') as tar:
            members = tar.getmembers()
            if sum(m.size for m in members) > 32*1024*1024:
                raise ValueError('Runtime expands beyond its size limit.')
            for member in members:
                target = stage/member.name
                if not member.isfile() or not target.resolve().is_relative_to(stage.resolve()):
                    raise ValueError('Unsafe runtime archive.')
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes(tar.extractfile(member).read())
        if not (stage/command/'command.py').is_file():
            raise ValueError('The runtime is incomplete.')
        old = home/'app.old'; app = home/'app'
        if old.exists(): shutil.rmtree(old)
        if app.exists(): app.rename(old)
        try: stage.rename(app)
        except OSError:
            if old.exists(): old.rename(app)
            raise
        (docs/'bin').mkdir(exist_ok=True)
        wrapper = docs/'bin'/command
        wrapper.write_bytes((app/command/'command.py').read_bytes()); wrapper.chmod(0o700)
        if old.exists(): shutil.rmtree(old)
    print(f"Installed {config['brand']}. Type {command} to open the local store.")
    print('Keep a-Shell open while pairing, signing or installing. The public portal never receives Apple account credentials.')


if __name__ == '__main__':
    try: main()
    except Exception as error: raise SystemExit(str(error))
