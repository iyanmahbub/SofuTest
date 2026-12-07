import json
from html.parser import HTMLParser
from pathlib import Path
import re
from urllib.parse import unquote, urlsplit

ROOT = Path(__file__).resolve().parents[2]


def https_url(value):
    parsed = urlsplit(value)
    if parsed.scheme != 'https' or not parsed.hostname or parsed.username or parsed.password:
        raise ValueError('Expected a public HTTPS URL')


class Assets(HTMLParser):
    def __init__(self):
        super().__init__()
        self.urls = []

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if tag in ('script', 'img', 'source') and attrs.get('src'):
            self.urls.append(attrs['src'])
        if tag == 'link' and attrs.get('href'):
            self.urls.append(attrs['href'])


def check_asset(root, page, value):
    url = urlsplit(value)
    if url.scheme or url.netloc or not url.path or url.path.startswith('/'):
        return
    path = (page.parent / unquote(url.path)).resolve()
    if not path.is_relative_to(root.resolve()) or not path.is_file() or path.stat().st_size == 0:
        raise ValueError(f'Missing or invalid asset: {page.relative_to(root)} -> {value}')


def validate(root):
    feed = json.loads((root / 'app-repo.json').read_text())
    apps = feed.get('apps')
    if not isinstance(apps, list) or not apps:
        raise ValueError('The release feed must contain apps')
    bundles = set()
    for app in apps:
        bundle = app['bundleIdentifier']
        if not bundle or bundle in bundles:
            raise ValueError('Duplicate or missing release bundle identifier')
        bundles.add(bundle)
        for version in [app] + app.get('versions', []):
            https_url(version['downloadURL'])
            if not isinstance(version.get('size'), int) or version['size'] <= 0:
                raise ValueError('Invalid package size')
            if 'sha256' in version and not re.fullmatch(r'[0-9a-fA-F]{64}', version['sha256']):
                raise ValueError('Invalid package checksum')
    repos = json.loads((root / 'repos.json').read_text())
    if not isinstance(repos, list) or not repos or len(repos) != len(set(repos)):
        raise ValueError('Repository list is empty or contains duplicates')
    for repo in repos:
        https_url(repo)
    config = json.loads((root / 'Docs/website/site-config.json').read_text())
    for key in ['baseURL', 'catalogURL', 'bootstrapURL']:
        https_url(config[key])
    if not config.get('brand') or not config.get('bundles', {}).get('stable'):
        raise ValueError('Missing site identity')


def validate_assets(site):
    for page in site.rglob('*.html'):
        parser = Assets()
        parser.feed(page.read_text())
        for value in parser.urls:
            check_asset(site, page, value)
    for stylesheet in site.rglob('*.css'):
        for value in re.findall(r'url\([\'"]?([^\)\'"]+)', stylesheet.read_text()):
            check_asset(site, stylesheet, value)
    for manifest in site.rglob('*.webmanifest'):
        for icon in json.loads(manifest.read_text()).get('icons', []):
            check_asset(site, manifest, icon['src'])


if __name__ == '__main__':
    import sys
    import tempfile
    sys.path.insert(0, str(ROOT / 'scripts'))
    from build_portal import build
    validate(ROOT)
    with tempfile.TemporaryDirectory() as directory:
        validate_assets(build(Path(directory) / 'site'))
