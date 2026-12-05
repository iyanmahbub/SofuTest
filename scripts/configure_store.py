"""Apply the portal identity and package the pinned on-device runtime."""
import ast
import gzip
import hashlib
import io
import json
from pathlib import Path
import re
import tarfile
from urllib.parse import urlsplit

ROOT = Path(__file__).resolve().parents[1]


def configure(output, config=None):
    config = config or json.loads((ROOT / 'Docs/website/site-config.json').read_text())
    if not re.fullmatch(r'[\w .-]{1,48}', config['brand']):
        raise ValueError('Use a plain-text brand name.')
    if not re.fullmatch(r'[a-z][a-z0-9+.-]*://', config['scheme']):
        raise ValueError('Invalid application scheme.')
    if not re.fullmatch(r'[a-z][a-z0-9_]{1,30}', config['runtimeCommand']):
        raise ValueError('Runtime command must be a Python identifier.')
    if not re.fullmatch(r'[\w.-]+/[\w.-]+', config['repository']):
        raise ValueError('Invalid repository.')
    for key in ('baseURL', 'bootstrapURL', 'altloadURL', 'zeusIcon', 'zeusMark'):
        url = urlsplit(config[key])
        if url.scheme != 'https' or not url.hostname or url.username or url.password:
            raise ValueError('Public endpoints must use HTTPS without credentials.')
    if config['releaseFeed'] != Path(config['releaseFeed']).name or not config['releaseFeed'].endswith('.json'):
        raise ValueError('Release feed must be a local JSON filename.')
    for bundle in config['bundles'].values():
        if not re.fullmatch(r'[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)+', bundle):
            raise ValueError('Invalid bundle identifier.')
    def apply(text):
        for channel in ('nightly', 'dev', 'stable'):
            old = 'ryuk2.anoxclan.com' + ('.'+channel if channel != 'stable' else '')
            text = text.replace(old, config['bundles'][channel])
        text = text.replace('https://iyanmahbub.github.io/SofuTest/', config['baseURL'])
        text = text.replace('iyanmahbub/SofuTest', config['repository'])
        text = text.replace('sofutest://', config['scheme'])
        text = text.replace('https://getzeus.app/icon-192.png', config['zeusIcon']).replace('https://getzeus.app/zeus-mark.svg', config['zeusMark'])
        text = text.replace('./app-repo.json', './'+config['releaseFeed'])
        return re.sub(r'SofuTest(?![-./\w])', lambda _: config['brand'], text)
    for path in output.rglob('*'):
        if path.is_file() and path.suffix in ('.html', '.js', '.webmanifest', '.xml', '.sh', '.py') and 'local-runtime' not in path.parts:
            path.write_text(apply(path.read_text()))
    if config['releaseFeed'] != 'app-repo.json':
        (output / config['releaseFeed']).write_bytes((output / 'app-repo.json').read_bytes())
    archive = output / 'assets/store-runtime.tar.gz'
    source = ROOT / 'Docs/assets/local-runtime'
    with archive.open('wb') as raw, gzip.GzipFile(filename='', fileobj=raw, mode='wb', mtime=0) as compressed, tarfile.open(fileobj=compressed, mode='w') as tar:
        for path in sorted(source.rglob('*')):
            if not path.is_file() or '__pycache__' in path.parts:
                continue
            relative = str(path.relative_to(source)).replace('baristore', config['runtimeCommand'])
            data = path.read_bytes()
            if path.suffix in ('.py', '.html', '.json'):
                text = data.decode().replace('barismd/BariStore', '__UPSTREAM__').replace('BariStore', config['brand']).replace('baristore', config['runtimeCommand']).replace('__UPSTREAM__', 'barismd/BariStore')
                text = text.replace('Open Minis', 'legacy terminal').replace('rootshell', 'legacy-terminal')
                if path.name == 'store.py':
                    text = text.replace('DEFAULT_SOURCES = [', 'DEFAULT_SOURCES = [\n    '+repr((config['baseURL']+config['releaseFeed'], config['brand']))+',')
                if path.name == 'update.py':
                    lines = text.splitlines(keepends=True)
                    replacements = {
                        'newer_available': 'def newer_available():\n    return False\n',
                        'download_and_replace': 'def download_and_replace(step):\n    raise RuntimeError("Rerun the portal install command to update this store.")\n',
                    }
                    functions = [node for node in ast.parse(text).body if isinstance(node, ast.FunctionDef) and node.name in replacements]
                    for node in sorted(functions, key=lambda node: node.lineno, reverse=True):
                        lines[node.lineno-1:node.end_lineno] = [replacements[node.name]]
                    text = ''.join(lines)
                data = text.encode()
            info = tarfile.TarInfo(relative); info.size = len(data); info.mode = 0o644
            tar.addfile(info, io.BytesIO(data))
    (output/'assets/store-runtime.sha256').write_text(hashlib.sha256(archive.read_bytes()).hexdigest()+'\n')
    # Source is not needed in the public shell; the archive includes its license.
    import shutil
    shutil.rmtree(output/'assets/local-runtime', ignore_errors=True)
