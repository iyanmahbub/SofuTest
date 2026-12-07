"""Run the imported regression suite against the configured runtime archive."""
from pathlib import Path
import subprocess
import sys
import tarfile
import tempfile
import json

ROOT = Path(__file__).resolve().parents[1]


def main():
    config = json.loads((ROOT/'Docs/website/site-config.json').read_text())
    with tempfile.TemporaryDirectory(prefix='store-runtime-test-') as directory:
        root = Path(directory); runtime = root/'runtime'; runtime.mkdir()
        tests = root/'tests'; tests.mkdir()
        with tarfile.open(ROOT/'_site/assets/store-runtime.tar.gz') as archive:
            for member in archive.getmembers():
                target = runtime/member.name
                if not member.isfile() or not target.resolve().is_relative_to(runtime.resolve()):
                    raise ValueError('Unsafe runtime member.')
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes(archive.extractfile(member).read())
        for source in (ROOT/'tests/local_runtime').glob('*.py'):
            text = source.read_text().replace('BariStore', config['brand']).replace('baristore', config['runtimeCommand'])
            text = text.replace('Open Minis', 'legacy terminal').replace('rootshell', 'legacy-terminal')
            if source.name == 'helpers.py':
                text = '\n'.join('ROOT = '+repr(str(runtime)) if line.startswith('ROOT =') else line for line in text.splitlines())+'\n'
            (tests/source.name).write_text(text)
        return subprocess.call([sys.executable, '-m', 'unittest', 'discover', '-s', str(tests), '-q'])


if __name__ == '__main__':
    raise SystemExit(main())
